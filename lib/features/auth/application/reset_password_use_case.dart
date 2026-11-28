import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';

/// Sets the new password with the token of the recovery email,
/// which IAM consumes on use.
class ResetPasswordUseCase {
  final AuthRepository repository;

  const ResetPasswordUseCase({required this.repository});

  Future<void> execute({required String token, required String newPassword}) {
    return repository.resetPassword(token: token, newPassword: newPassword);
  }
}
