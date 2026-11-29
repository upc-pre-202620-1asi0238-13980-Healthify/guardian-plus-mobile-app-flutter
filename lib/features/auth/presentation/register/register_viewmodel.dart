import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/auth/application/get_email_availability_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/register_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/sign_in_with_google_use_case.dart';
import 'package:guardian_plus_app/features/auth/presentation/common/auth_components.dart';
import 'package:guardian_plus_app/features/auth/presentation/register/register_state.dart';

class RegisterNavigation {
  final String userAccountId;
  final String email;

  const RegisterNavigation({required this.userAccountId, required this.email});
}

class RegisterViewmodel extends ChangeNotifier {
  final RegisterUseCase registerUseCase;
  final GetEmailAvailabilityUseCase getEmailAvailability;
  final SignInWithGoogleUseCase signInWithGoogleUseCase;

  RegisterViewmodel({
    required this.registerUseCase,
    required this.getEmailAvailability,
    required this.signInWithGoogleUseCase,
  });

  RegisterState _state = const RegisterState();

  RegisterState get state => _state;

  void togglePasswordVisibility() {
    _state = _state.copyWith(isPasswordHidden: !_state.isPasswordHidden);

    notifyListeners();
  }

  void clearError() {
    if (_state.errorMessage == null) {
      return;
    }

    _state = _state.copyWith(errorMessage: null);

    notifyListeners();
  }

  Future<RegisterNavigation?> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (_state.isLoading) {
      return null;
    }

    final normalizedName = fullName.trim();

    final normalizedEmail = email.trim();

    if (normalizedName.isEmpty ||
        normalizedEmail.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _setError('Completa todos los campos para continuar');

      return null;
    }

    if (!isValidEmail(normalizedEmail)) {
      _setError('Ingresa un correo electrónico válido');

      return null;
    }

    if (password.length < minPasswordLength) {
      _setError('La contraseña debe tener al menos 8 caracteres');

      return null;
    }

    if (password != confirmPassword) {
      _setError('Las contraseñas no coinciden');

      return null;
    }

    _state = _state.copyWith(isLoading: true, errorMessage: null);

    notifyListeners();

    try {
      // IAM keeps one account per email; asking first gives a clear
      // message before sending the password
      final available = await _isEmailAvailable(normalizedEmail);

      if (!available) {
        _state = _state.copyWith(
          isLoading: false,
          errorMessage: 'Ya existe una cuenta con este correo',
        );

        notifyListeners();

        return null;
      }

      final account = await registerUseCase.execute(
        fullName: normalizedName,
        email: normalizedEmail,
        password: password,
      );

      _state = _state.copyWith(isLoading: false, errorMessage: null);

      notifyListeners();

      return RegisterNavigation(
        userAccountId: account.id,
        email: account.email,
      );
    } catch (error) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );

      notifyListeners();

      return null;
    }
  }

  /// The platform creates the account of a new Google user, so signing up with Google is signing in.
  /// Returns true once the platform session is kept; false when it failed or the user closed Google's picker.
  Future<bool> signUpWithGoogle() async {
    if (_state.isLoading) {
      return false;
    }

    _state = _state.copyWith(isLoading: true, errorMessage: null);

    notifyListeners();

    try {
      final session = await signInWithGoogleUseCase.execute();

      _state = _state.copyWith(isLoading: false);

      notifyListeners();

      return session != null;
    } catch (error) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );

      notifyListeners();

      return false;
    }
  }

  // When the check itself fails, the sign-up goes on and IAM decides
  Future<bool> _isEmailAvailable(String email) async {
    try {
      return await getEmailAvailability.execute(email);
    } catch (_) {
      return true;
    }
  }

  void _setError(String message) {
    _state = _state.copyWith(errorMessage: message);

    notifyListeners();
  }
}
