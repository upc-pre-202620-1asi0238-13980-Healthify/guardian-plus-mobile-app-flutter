import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/remote/auth_dtos.dart';

class AuthApi {
  final ApiClient apiClient;

  const AuthApi({required this.apiClient});

  Future<RegisteredUserAccountDto> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final json = await apiClient.post(
      'auth/register',
      authenticated: false,
      body: {'fullName': fullName, 'email': email, 'password': password},
    );

    return RegisteredUserAccountDto.fromJson(
      Map<String, dynamic>.from(json as Map),
    );
  }

  Future<OtpChallengeDto> login({
    required String email,
    required String password,
  }) async {
    final json = await apiClient.post(
      'auth/login',
      authenticated: false,
      body: {'email': email, 'password': password},
    );

    return OtpChallengeDto.fromJson(Map<String, dynamic>.from(json as Map));
  }

  Future<void> verifyEmail({
    required String userAccountId,
    required String code,
  }) async {
    await apiClient.post(
      'auth/verify-email',
      authenticated: false,
      body: {'userAccountId': userAccountId, 'code': code},
    );
  }

  Future<void> resendEmailVerification(String userAccountId) async {
    await apiClient.post(
      'auth/verify-email/resend',
      authenticated: false,
      body: {'userAccountId': userAccountId},
    );
  }

  Future<AuthenticatedSessionDto> verifyOtp({
    required String userAccountId,
    required String code,
  }) async {
    final json = await apiClient.post(
      'auth/otp/verify',
      authenticated: false,
      body: {'userAccountId': userAccountId, 'code': code},
    );

    return AuthenticatedSessionDto.fromJson(
      Map<String, dynamic>.from(json as Map),
    );
  }

  Future<AuthenticatedSessionDto> signInWithGoogle(String idToken) async {
    final json = await apiClient.post(
      'auth/google',
      authenticated: false,
      body: {'idToken': idToken},
    );

    return AuthenticatedSessionDto.fromJson(
      Map<String, dynamic>.from(json as Map),
    );
  }

  Future<void> resendOtp(String userAccountId) async {
    await apiClient.post(
      'auth/otp/resend',
      authenticated: false,
      body: {'userAccountId': userAccountId},
    );
  }

  Future<void> requestPasswordReset(String email) async {
    await apiClient.post(
      'auth/password-reset/request',
      authenticated: false,
      body: {'email': email},
    );
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await apiClient.post(
      'auth/password-reset/confirm',
      authenticated: false,
      body: {'token': token, 'newPassword': newPassword},
    );
  }

  Future<EmailAvailabilityDto> getEmailAvailability(String email) async {
    final json = await apiClient.get(
      'user-accounts/availability?email=${Uri.encodeQueryComponent(email)}',
      authenticated: false,
    );

    return EmailAvailabilityDto.fromJson(
      Map<String, dynamic>.from(json as Map),
    );
  }

  /// Needs the session token: the platform answers with the account it belongs to.
  Future<UserAccountDto> getCurrentUserAccount() async {
    final json = await apiClient.get('user-accounts/me');

    return UserAccountDto.fromJson(Map<String, dynamic>.from(json as Map));
  }
}
