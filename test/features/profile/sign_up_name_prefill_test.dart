import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/auth/application/get_current_user_account_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/register_use_case.dart';
import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/authenticated_session.dart';
import 'package:guardian_plus_app/features/auth/domain/registered_user_account.dart';
import 'package:guardian_plus_app/features/auth/domain/session_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/local/shared_preferences_sign_up_name_repository.dart';
import 'package:guardian_plus_app/features/profile/application/care_context_load.dart';
import 'package:guardian_plus_app/features/profile/application/load_care_context_use_case.dart';
import 'package:guardian_plus_app/features/profile/domain/care_relationship.dart';
import 'package:guardian_plus_app/features/profile/domain/profile_repository.dart';
import 'package:guardian_plus_app/features/profile/domain/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _userAccountId = 'user-1';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<RegisteredUserAccount> register({
    required String fullName,
    required String email,
    required String password,
  }) async => RegisteredUserAccount(id: _userAccountId, email: email);

  @override
  Future<UserAccount> getCurrentUserAccount() async =>
      const UserAccount(id: _userAccountId, email: 'ana@example.com');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSessionRepository implements SessionRepository {
  @override
  AuthenticatedSession? currentSession() => AuthenticatedSession(
    userAccountId: _userAccountId,
    accessToken: 'access-token',
    expiresAt: DateTime.utc(2030),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileRepository implements ProfileRepository {
  UserProfile? userProfile;

  @override
  Future<UserProfile?> findUserProfile(String userId) async => userProfile;

  @override
  Future<List<CareRelationship>> getCareRelationships(String userId) async =>
      const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late SharedPreferencesSignUpNameRepository signUpNameRepository;
  late _FakeProfileRepository profileRepository;
  late RegisterUseCase register;
  late LoadCareContextUseCase loadCareContext;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    signUpNameRepository = SharedPreferencesSignUpNameRepository(
      preferences: await SharedPreferences.getInstance(),
    );
    profileRepository = _FakeProfileRepository();
    register = RegisterUseCase(
      repository: _FakeAuthRepository(),
      signUpNameRepository: signUpNameRepository,
    );
    loadCareContext = LoadCareContextUseCase(
      sessionRepository: _FakeSessionRepository(),
      getCurrentUserAccount: GetCurrentUserAccountUseCase(
        repository: _FakeAuthRepository(),
      ),
      profileRepository: profileRepository,
      careContextStore: CareContextStore(),
      signUpNameRepository: signUpNameRepository,
    );
  });

  test('the sign-up keeps the full name of the new account', () async {
    await register.execute(
      fullName: '  Ana Torres Ruiz ',
      email: 'ana@example.com',
      password: 'Guardian2026!',
    );

    expect(
      signUpNameRepository.findFullName(_userAccountId),
      'Ana Torres Ruiz',
    );
  });

  test('the onboarding suggests the name typed at sign-up', () async {
    signUpNameRepository.save(
      userAccountId: _userAccountId,
      fullName: 'Ana Torres Ruiz',
    );

    final load =
        await loadCareContext.execute() as CareContextOnboardingRequired;

    expect(load.needsUserProfile, isTrue);
    expect(load.suggestedFullName, 'Ana Torres Ruiz');
  });

  test('suggests nothing when the account has no sign-up name', () async {
    final load =
        await loadCareContext.execute() as CareContextOnboardingRequired;

    expect(load.suggestedFullName, isNull);
  });

  test('forgets the sign-up name once the profile exists', () async {
    signUpNameRepository.save(
      userAccountId: _userAccountId,
      fullName: 'Ana Torres Ruiz',
    );
    profileRepository.userProfile = const UserProfile(
      id: 'profile-1',
      userId: _userAccountId,
      firstName: 'Ana',
      lastName: 'Torres Ruiz',
      phoneNumber: '+51987654321',
    );

    final load =
        await loadCareContext.execute() as CareContextOnboardingRequired;

    expect(load.needsUserProfile, isFalse);
    expect(load.suggestedFullName, isNull);
    expect(signUpNameRepository.findFullName(_userAccountId), isNull);
  });
}
