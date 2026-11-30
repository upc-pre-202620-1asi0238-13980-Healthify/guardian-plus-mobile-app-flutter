import 'package:guardian_plus_app/features/auth/domain/authenticated_session.dart';
import 'package:guardian_plus_app/features/auth/domain/login_outcome.dart';
import 'package:guardian_plus_app/features/auth/domain/registered_user_account.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account_not_found_exception.dart';

abstract interface class AuthRepository {
  Future<RegisteredUserAccount> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<LoginOutcome> login({required String email, required String password});

  Future<void> verifyEmail({
    required String userAccountId,
    required String code,
  });

  Future<void> resendEmailVerification(String userAccountId);

  Future<AuthenticatedSession> verifyOtp({
    required String userAccountId,
    required String code,
  });

  Future<void> resendOtp(String userAccountId);

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<bool> isEmailAvailable(String email);

  /// Signs in the account of the Google ID token, creating it the first time.
  Future<AuthenticatedSession> signInWithGoogle(String idToken);

  /// The account the session token belongs to. Throws
  /// [UserAccountNotFoundException] if it no longer exists.
  Future<UserAccount> getCurrentUserAccount();
}
