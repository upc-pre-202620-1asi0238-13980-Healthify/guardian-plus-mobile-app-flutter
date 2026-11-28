import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/features/auth/application/login_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/sign_in_with_google_use_case.dart';
import 'package:guardian_plus_app/features/auth/domain/authenticated_session.dart';
import 'package:guardian_plus_app/features/auth/domain/google_id_token_provider.dart';
import 'package:guardian_plus_app/features/auth/domain/session_repository.dart';
import 'package:guardian_plus_app/features/auth/presentation/login_viewmodel.dart';

import 'fakes.dart';

final _session = AuthenticatedSession(
  userAccountId: 'user-1',
  accessToken: 'access-token',
  expiresAt: DateTime.utc(2030),
);

class _FakeGoogleIdTokenProvider implements GoogleIdTokenProvider {
  Object? error;

  @override
  Future<String> requestIdToken() async {
    if (error != null) {
      throw error!;
    }
    return 'google-id-token';
  }
}

class _FakeAuthRepository extends FakeAuthRepository {
  String? receivedIdToken;
  Object? error;

  @override
  Future<AuthenticatedSession> signInWithGoogle(String idToken) async {
    receivedIdToken = idToken;
    if (error != null) {
      throw error!;
    }
    return _session;
  }
}

class _FakeSessionRepository implements SessionRepository {
  AuthenticatedSession? saved;

  @override
  AuthenticatedSession? currentSession() => saved;

  @override
  void save(AuthenticatedSession session) => saved = session;

  @override
  void clear() => saved = null;
}

void main() {
  late _FakeGoogleIdTokenProvider googleIdTokenProvider;
  late _FakeAuthRepository repository;
  late _FakeSessionRepository sessionRepository;
  late SignInWithGoogleUseCase useCase;

  setUp(() {
    googleIdTokenProvider = _FakeGoogleIdTokenProvider();
    repository = _FakeAuthRepository();
    sessionRepository = _FakeSessionRepository();
    useCase = SignInWithGoogleUseCase(
      googleIdTokenProvider: googleIdTokenProvider,
      repository: repository,
      sessionRepository: sessionRepository,
    );
  });

  group('SignInWithGoogleUseCase', () {
    test('exchanges the Google ID token and keeps the session', () async {
      final session = await useCase.execute();

      expect(repository.receivedIdToken, 'google-id-token');
      expect(session, same(_session));
      expect(sessionRepository.saved, same(_session));
    });

    test(
      'returns null without calling the platform when the user cancels',
      () async {
        googleIdTokenProvider.error = const GoogleSignInCancelled();

        final session = await useCase.execute();

        expect(session, isNull);
        expect(repository.receivedIdToken, isNull);
        expect(sessionRepository.saved, isNull);
      },
    );

    test('keeps no session when the platform rejects the token', () async {
      repository.error = const ApiException('Token inválido', statusCode: 401);

      await expectLater(useCase.execute(), throwsA(isA<ApiException>()));
      expect(sessionRepository.saved, isNull);
    });
  });

  group('LoginViewmodel.signInWithGoogle', () {
    late LoginViewmodel viewModel;

    setUp(() {
      viewModel = LoginViewmodel(
        loginUseCase: LoginUseCase(repository: repository),
        signInWithGoogleUseCase: useCase,
      );
    });

    test('succeeds and stops loading', () async {
      expect(await viewModel.signInWithGoogle(), isTrue);
      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.errorMessage, isNull);
    });

    test('fails silently when the user cancels', () async {
      googleIdTokenProvider.error = const GoogleSignInCancelled();

      expect(await viewModel.signInWithGoogle(), isFalse);
      expect(viewModel.state.errorMessage, isNull);
    });

    test('shows the error when Google gives no token', () async {
      googleIdTokenProvider.error = const GoogleSignInFailure();

      expect(await viewModel.signInWithGoogle(), isFalse);
      expect(viewModel.state.errorMessage, GoogleSignInFailure.defaultMessage);
      expect(viewModel.state.isLoading, isFalse);
    });

    test('shows the platform message when it rejects the token', () async {
      repository.error = const ApiException('Token inválido', statusCode: 401);

      expect(await viewModel.signInWithGoogle(), isFalse);
      expect(viewModel.state.errorMessage, 'Token inválido');
    });
  });
}
