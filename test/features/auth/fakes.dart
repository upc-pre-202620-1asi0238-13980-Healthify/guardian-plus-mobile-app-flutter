import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/authenticated_session.dart';
import 'package:guardian_plus_app/features/auth/domain/google_id_token_provider.dart';
import 'package:guardian_plus_app/features/auth/domain/login_outcome.dart';
import 'package:guardian_plus_app/features/auth/domain/registered_user_account.dart';
import 'package:guardian_plus_app/features/auth/domain/session_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/sign_up_name_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account.dart';

class FakeAuthRepository implements AuthRepository {
  bool emailAvailable = true;
  bool failAvailability = false;
  ApiException? failure;

  final registered = <String>[];
  final resetRequests = <String>[];
  final resets = <({String token, String newPassword})>[];

  @override
  Future<bool> isEmailAvailable(String email) async {
    if (failAvailability) {
      throw const ApiException('No se pudo conectar con el servidor.');
    }
    return emailAvailable;
  }

  @override
  Future<RegisteredUserAccount> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (failure != null) throw failure!;
    registered.add(email);
    return RegisteredUserAccount(id: 'account-1', email: email);
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    if (failure != null) throw failure!;
    resetRequests.add(email);
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    if (failure != null) throw failure!;
    resets.add((token: token, newPassword: newPassword));
  }

  @override
  Future<LoginOutcome> login({
    required String email,
    required String password,
  }) async => const SecondFactorRequired('account-1');

  @override
  Future<void> verifyEmail({
    required String userAccountId,
    required String code,
  }) async {}

  @override
  Future<void> resendEmailVerification(String userAccountId) async {}

  @override
  Future<AuthenticatedSession> verifyOtp({
    required String userAccountId,
    required String code,
  }) async => AuthenticatedSession(
    userAccountId: userAccountId,
    accessToken: 'token',
    expiresAt: DateTime.utc(2100),
  );

  @override
  Future<void> resendOtp(String userAccountId) async {}

  @override
  Future<AuthenticatedSession> signInWithGoogle(String idToken) async =>
      AuthenticatedSession(
        userAccountId: 'account-1',
        accessToken: 'token',
        expiresAt: DateTime.utc(2100),
      );

  UserAccount currentUserAccount = const UserAccount(
    id: 'account-1',
    email: 'maria@correo.com',
  );

  ApiException? currentAccountFailure;

  @override
  Future<UserAccount> getCurrentUserAccount() async {
    if (currentAccountFailure != null) throw currentAccountFailure!;
    return currentUserAccount;
  }
}

class FakeGoogleIdTokenProvider implements GoogleIdTokenProvider {
  Object? error;

  @override
  Future<String> requestIdToken() async {
    if (error != null) {
      throw error!;
    }
    return 'google-id-token';
  }
}

class FakeSessionRepository implements SessionRepository {
  AuthenticatedSession? saved;

  @override
  AuthenticatedSession? currentSession() => saved;

  @override
  void save(AuthenticatedSession session) => saved = session;

  @override
  void clear() => saved = null;
}

class FakeSignUpNameRepository implements SignUpNameRepository {
  final names = <String, String>{};

  @override
  String? findFullName(String userAccountId) => names[userAccountId];

  @override
  void save({required String userAccountId, required String fullName}) =>
      names[userAccountId] = fullName;

  @override
  void remove(String userAccountId) => names.remove(userAccountId);
}
