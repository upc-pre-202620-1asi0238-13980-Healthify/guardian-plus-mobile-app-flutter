import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account.dart';

/// The signed-in account (/user-accounts/me), resolved by the platform from the session token.
class GetCurrentUserAccountUseCase {
  final AuthRepository repository;

  const GetCurrentUserAccountUseCase({required this.repository});

  Future<UserAccount> execute() {
    return repository.getCurrentUserAccount();
  }
}
