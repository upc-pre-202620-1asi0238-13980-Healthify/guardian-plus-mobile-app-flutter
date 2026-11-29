import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/registered_user_account.dart';
import 'package:guardian_plus_app/features/auth/domain/sign_up_name_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;
  final SignUpNameRepository signUpNameRepository;

  const RegisterUseCase({
    required this.repository,
    required this.signUpNameRepository,
  });

  Future<RegisteredUserAccount> execute({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final account = await repository.register(
      fullName: fullName,
      email: email,
      password: password,
    );

    // Kept for the profile onboarding, which comes after the first sign-in
    signUpNameRepository.save(
      userAccountId: account.id,
      fullName: fullName.trim(),
    );

    return account;
  }
}
