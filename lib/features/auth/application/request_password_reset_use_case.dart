import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';

class RequestPasswordResetUseCase {
  final AuthRepository repository;

  const RequestPasswordResetUseCase({required this.repository});

  Future<void> execute(String email) {
    return repository.requestPasswordReset(email);
  }
}
