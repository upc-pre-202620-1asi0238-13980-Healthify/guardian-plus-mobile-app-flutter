import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/authenticated_session.dart';
import 'package:guardian_plus_app/features/auth/domain/login_outcome.dart';
import 'package:guardian_plus_app/features/auth/domain/registered_user_account.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account_not_found_exception.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/remote/auth_api.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/remote/auth_dtos.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthApi api;

  const AuthRepositoryImpl({required this.api});

  @override
  Future<RegisteredUserAccount> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final dto = await api.register(
      fullName: fullName,
      email: email,
      password: password,
    );

    return RegisteredUserAccount(id: dto.id, email: dto.email);
  }

  @override
  Future<LoginOutcome> login({
    required String email,
    required String password,
  }) async {
    try {
      final challenge = await api.login(email: email, password: password);

      return SecondFactorRequired(challenge.userAccountId);
    } on ApiException catch (error) {
      final userAccountId = error.details;

      if (error.code == 'EMAIL_NOT_VERIFIED' &&
          userAccountId != null &&
          userAccountId.trim().isNotEmpty) {
        return EmailVerificationRequired(userAccountId);
      }

      rethrow;
    }
  }

  @override
  Future<void> verifyEmail({
    required String userAccountId,
    required String code,
  }) {
    return api.verifyEmail(userAccountId: userAccountId, code: code);
  }

  @override
  Future<void> resendEmailVerification(String userAccountId) {
    return api.resendEmailVerification(userAccountId);
  }

  @override
  Future<AuthenticatedSession> verifyOtp({
    required String userAccountId,
    required String code,
  }) async {
    final dto = await api.verifyOtp(userAccountId: userAccountId, code: code);

    return _toSession(dto);
  }

  @override
  Future<AuthenticatedSession> signInWithGoogle(String idToken) async {
    return _toSession(await api.signInWithGoogle(idToken));
  }

  @override
  Future<void> resendOtp(String userAccountId) {
    return api.resendOtp(userAccountId);
  }

  @override
  Future<void> requestPasswordReset(String email) {
    return api.requestPasswordReset(email);
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) {
    return api.resetPassword(token: token, newPassword: newPassword);
  }

  @override
  Future<bool> isEmailAvailable(String email) async {
    final dto = await api.getEmailAvailability(email);

    return dto.available;
  }

  @override
  Future<UserAccount> getCurrentUserAccount() async {
    final UserAccountDto dto;
    try {
      dto = await api.getCurrentUserAccount();
    } on ApiException catch (error) {
      // The token is still valid, but the account it names is gone
      if (error.statusCode == 404) {
        throw UserAccountNotFoundException(error.message);
      }
      rethrow;
    }

    return UserAccount(id: dto.id, email: dto.email);
  }

  AuthenticatedSession _toSession(AuthenticatedSessionDto dto) {
    return AuthenticatedSession(
      userAccountId: dto.userAccountId,
      accessToken: dto.accessToken,
      expiresAt: DateTime.parse(dto.expiresAt).toUtc(),
    );
  }
}
