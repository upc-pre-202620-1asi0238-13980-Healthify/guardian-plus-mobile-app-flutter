import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/features/auth/application/request_password_reset_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/reset_password_use_case.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/forgot_password_view_model.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/reset_password_view_model.dart';

import 'fakes.dart';

void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  group('ForgotPasswordViewModel', () {
    ForgotPasswordViewModel createViewModel() => ForgotPasswordViewModel(
      requestPasswordReset: RequestPasswordResetUseCase(repository: repository),
    );

    test('emails the recovery code', () async {
      final viewModel = createViewModel();

      expect(await viewModel.requestReset(' maria@correo.com '), isTrue);
      expect(repository.resetRequests, ['maria@correo.com']);
    });

    test('rejects an invalid email without calling IAM', () async {
      final viewModel = createViewModel();

      expect(await viewModel.requestReset('maria'), isFalse);
      expect(
        viewModel.state.errorMessage,
        'Ingresa un correo electrónico válido',
      );
      expect(repository.resetRequests, isEmpty);
    });

    test('shows why IAM rejected the request', () async {
      repository.failure = const ApiException('Cuenta no encontrada');
      final viewModel = createViewModel();

      expect(await viewModel.requestReset('maria@correo.com'), isFalse);
      expect(viewModel.state.errorMessage, 'Cuenta no encontrada');
      expect(viewModel.state.isLoading, isFalse);
    });
  });

  group('ResetPasswordViewModel', () {
    ResetPasswordViewModel createViewModel() => ResetPasswordViewModel(
      resetPassword: ResetPasswordUseCase(repository: repository),
    );

    test('saves the new password with the trimmed token', () async {
      final viewModel = createViewModel();

      final done = await viewModel.reset(
        token: ' 123456 ',
        newPassword: 'nueva1234',
        confirmPassword: 'nueva1234',
      );

      expect(done, isTrue);
      expect(repository.resets.single.token, '123456');
      expect(repository.resets.single.newPassword, 'nueva1234');
    });

    test('rejects a password shorter than the minimum', () async {
      final viewModel = createViewModel();

      final done = await viewModel.reset(
        token: '123456',
        newPassword: 'corta',
        confirmPassword: 'corta',
      );

      expect(done, isFalse);
      expect(
        viewModel.state.errorMessage,
        'La contraseña debe tener al menos 8 caracteres',
      );
      expect(repository.resets, isEmpty);
    });

    test('asks for every field', () async {
      final viewModel = createViewModel();

      final done = await viewModel.reset(
        token: '',
        newPassword: 'nueva1234',
        confirmPassword: 'nueva1234',
      );

      expect(done, isFalse);
      expect(
        viewModel.state.errorMessage,
        'Completa todos los campos para continuar',
      );
    });
  });
}
