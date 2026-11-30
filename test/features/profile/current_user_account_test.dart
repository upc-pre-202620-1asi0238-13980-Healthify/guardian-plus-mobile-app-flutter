import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/auth/application/get_current_user_account_use_case.dart';
import 'package:guardian_plus_app/features/auth/domain/authenticated_session.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account_not_found_exception.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/remote/auth_api.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/repositories/auth_repository_impl.dart';
import 'package:guardian_plus_app/features/profile/application/care_context_load.dart';
import 'package:guardian_plus_app/features/profile/application/load_care_context_use_case.dart';
import 'package:guardian_plus_app/features/profile/domain/care_relationship.dart';
import 'package:guardian_plus_app/features/profile/domain/profile_repository.dart';
import 'package:guardian_plus_app/features/profile/domain/user_profile.dart';
import 'package:guardian_plus_app/features/profile/presentation/personal_data/personal_data_view_model.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../auth/fakes.dart';

class _FakeProfileRepository implements ProfileRepository {
  final requestedUserIds = <String>[];

  @override
  Future<UserProfile?> findUserProfile(String userId) async {
    requestedUserIds.add(userId);
    return UserProfile(
      id: 'profile-1',
      userId: userId,
      firstName: 'María',
      lastName: 'Rodríguez',
      phoneNumber: '+51987654321',
    );
  }

  @override
  Future<List<CareRelationship>> getCareRelationships(String userId) async =>
      const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeAuthRepository authRepository;
  late _FakeProfileRepository profileRepository;

  setUp(() {
    authRepository = FakeAuthRepository();
    profileRepository = _FakeProfileRepository();
  });

  group('LoadCareContextUseCase', () {
    late FakeSessionRepository sessionRepository;
    late CareContextStore careContextStore;

    LoadCareContextUseCase createUseCase() {
      sessionRepository = FakeSessionRepository();
      careContextStore = CareContextStore();
      // The id kept on the device is not trusted; the platform resolves the account from the token
      sessionRepository.save(
        AuthenticatedSession(
          userAccountId: 'stale-account-id',
          accessToken: 'token',
          expiresAt: DateTime.utc(2100),
        ),
      );
      return LoadCareContextUseCase(
        sessionRepository: sessionRepository,
        getCurrentUserAccount: GetCurrentUserAccountUseCase(
          repository: authRepository,
        ),
        profileRepository: profileRepository,
        careContextStore: careContextStore,
        signUpNameRepository: FakeSignUpNameRepository(),
      );
    }

    test('loads the profile of the account the platform resolves', () async {
      authRepository.currentUserAccount = const UserAccount(
        id: 'account-from-token',
        email: 'maria@correo.com',
      );

      final load = await createUseCase().execute();

      expect(load, isA<CareContextOnboardingRequired>());
      expect(profileRepository.requestedUserIds, ['account-from-token']);
    });

    test(
      'fails without loading the profile when the token is invalid',
      () async {
        authRepository.currentAccountFailure = const ApiException(
          'Sesión inválida',
          statusCode: 401,
        );

        await expectLater(
          createUseCase().execute(),
          throwsA(isA<ApiException>()),
        );
        expect(profileRepository.requestedUserIds, isEmpty);
      },
    );

    test('ends the session when its account no longer exists', () async {
      authRepository.currentAccountFailure = const UserAccountNotFoundException(
        'Cuenta de usuario no encontrada',
      );
      final useCase = createUseCase();
      careContextStore.save(
        const CareContext(
          userAccountId: 'stale-account-id',
          userFullName: 'María Rojas',
          careRecipientProfileId: 'elena',
          careRecipientName: 'Elena Rojas',
        ),
      );

      final load = await useCase.execute();

      expect(load, isA<CareContextSessionEnded>());
      expect(sessionRepository.currentSession(), isNull);
      expect(careContextStore.current, isNull);
      expect(profileRepository.requestedUserIds, isEmpty);
    });
  });

  group('AuthRepositoryImpl', () {
    AuthRepositoryImpl repositoryAnswering(int statusCode) =>
        AuthRepositoryImpl(
          api: AuthApi(
            apiClient: ApiClient(
              client: MockClient(
                (request) async => http.Response(
                  '{"code":"NOT_FOUND","message":"Cuenta de usuario no encontrada"}',
                  statusCode,
                ),
              ),
              baseUrl: 'https://api.test/api/v1/',
            ),
          ),
        );

    test('tells an account that no longer exists apart', () async {
      await expectLater(
        repositoryAnswering(404).getCurrentUserAccount(),
        throwsA(isA<UserAccountNotFoundException>()),
      );
    });

    test('keeps any other failure as it is', () async {
      await expectLater(
        repositoryAnswering(500).getCurrentUserAccount(),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('PersonalDataViewModel', () {
    PersonalDataViewModel createViewModel() => PersonalDataViewModel(
      repository: profileRepository,
      getCurrentUserAccount: GetCurrentUserAccountUseCase(
        repository: authRepository,
      ),
      userId: 'account-1',
    );

    test('shows the email of the signed-in account', () async {
      final viewModel = createViewModel();

      await viewModel.load();

      expect(viewModel.email, 'maria@correo.com');
      expect(viewModel.profile?.firstName, 'María');
      expect(viewModel.errorMessage, isNull);
    });

    test('still loads the profile when the email cannot be fetched', () async {
      authRepository.currentAccountFailure = const ApiException(
        'No se pudo conectar con el servidor.',
      );
      final viewModel = createViewModel();

      await viewModel.load();

      expect(viewModel.email, isNull);
      expect(viewModel.profile, isNotNull);
      expect(viewModel.errorMessage, isNull);
    });
  });
}
