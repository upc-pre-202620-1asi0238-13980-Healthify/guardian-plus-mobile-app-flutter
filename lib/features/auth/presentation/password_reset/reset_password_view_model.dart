import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/auth/application/reset_password_use_case.dart';
import 'package:guardian_plus_app/features/auth/presentation/common/auth_components.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/reset_password_state.dart';

class ResetPasswordViewModel extends ChangeNotifier {
  final ResetPasswordUseCase resetPassword;

  ResetPasswordViewModel({required this.resetPassword});

  ResetPasswordState _state = const ResetPasswordState();

  ResetPasswordState get state => _state;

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

  /// True once IAM accepted the token and saved the new password.
  Future<bool> reset({
    required String token,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (_state.isLoading) {
      return false;
    }

    final normalizedToken = token.trim();

    if (normalizedToken.isEmpty ||
        newPassword.isEmpty ||
        confirmPassword.isEmpty) {
      _setError('Completa todos los campos para continuar');

      return false;
    }

    if (newPassword.length < minPasswordLength) {
      _setError('La contraseña debe tener al menos 8 caracteres');

      return false;
    }

    if (newPassword != confirmPassword) {
      _setError('Las contraseñas no coinciden');

      return false;
    }

    _state = _state.copyWith(isLoading: true, errorMessage: null);

    notifyListeners();

    try {
      await resetPassword.execute(
        token: normalizedToken,
        newPassword: newPassword,
      );

      _state = _state.copyWith(isLoading: false);

      notifyListeners();

      return true;
    } catch (error) {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );

      notifyListeners();

      return false;
    }
  }

  void _setError(String message) {
    _state = _state.copyWith(errorMessage: message);

    notifyListeners();
  }
}
