import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/auth/application/request_password_reset_use_case.dart';
import 'package:guardian_plus_app/features/auth/presentation/common/auth_components.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/forgot_password_state.dart';

class ForgotPasswordViewModel extends ChangeNotifier {
  final RequestPasswordResetUseCase requestPasswordReset;

  ForgotPasswordViewModel({required this.requestPasswordReset});

  ForgotPasswordState _state = const ForgotPasswordState();

  ForgotPasswordState get state => _state;

  void clearError() {
    if (_state.errorMessage == null) {
      return;
    }

    _state = _state.copyWith(errorMessage: null);

    notifyListeners();
  }

  /// True once the recovery code was emailed.
  Future<bool> requestReset(String email) async {
    if (_state.isLoading) {
      return false;
    }

    final normalizedEmail = email.trim();

    if (!isValidEmail(normalizedEmail)) {
      _state = _state.copyWith(
        errorMessage: 'Ingresa un correo electrónico válido',
      );

      notifyListeners();

      return false;
    }

    _state = _state.copyWith(isLoading: true, errorMessage: null);

    notifyListeners();

    try {
      await requestPasswordReset.execute(normalizedEmail);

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
}
