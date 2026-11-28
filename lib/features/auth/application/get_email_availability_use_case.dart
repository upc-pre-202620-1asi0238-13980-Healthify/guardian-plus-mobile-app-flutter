import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';

/// IAM keeps one account per email; asking first gives a clear
/// message before the password is sent.
class GetEmailAvailabilityUseCase {
  final AuthRepository repository;

  const GetEmailAvailabilityUseCase({required this.repository});

  Future<bool> execute(String email) {
    return repository.isEmailAvailable(email);
  }
}
