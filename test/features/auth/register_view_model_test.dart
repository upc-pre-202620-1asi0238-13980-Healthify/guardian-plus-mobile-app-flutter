import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/features/auth/application/get_email_availability_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/register_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/sign_in_with_google_use_case.dart';
import 'package:guardian_plus_app/features/auth/domain/google_id_token_provider.dart';
import 'package:guardian_plus_app/features/auth/presentation/register/register_viewmodel.dart';

import 'fakes.dart';

void main() {
  late FakeAuthRepository repository;
  late FakeGoogleIdTokenProvider googleIdTokenProvider;
  late FakeSessionRepository sessionRepository;

  RegisterViewmodel createViewModel() {
    return RegisterViewmodel(
      registerUseCase: RegisterUseCase(
        repository: repository,
        signUpNameRepository: FakeSignUpNameRepository(),
      ),
      getEmailAvailability: GetEmailAvailabilityUseCase(repository: repository),
      signInWithGoogleUseCase: SignInWithGoogleUseCase(
        googleIdTokenProvider: googleIdTokenProvider,
        repository: repository,
        sessionRepository: sessionRepository,
      ),
    );
  }

  Future<RegisterNavigation?> register(
    RegisterViewmodel viewModel, {
    String password = 'secreta123',
    String confirmPassword = 'secreta123',
  }) {
    return viewModel.register(
      fullName: 'María Rodríguez',
      email: 'maria@correo.com',
      password: password,
      confirmPassword: confirmPassword,
    );
  }

  setUp(() {
    repository = FakeAuthRepository();
    googleIdTokenProvider = FakeGoogleIdTokenProvider();
    sessionRepository = FakeSessionRepository();
  });

  test('creates the account and moves on to the email verification', () async {
    final navigation = await register(createViewModel());

    expect(navigation?.userAccountId, 'account-1');
    expect(navigation?.email, 'maria@correo.com');
    expect(repository.registered, ['maria@correo.com']);
  });

  test('rejects an email that already has an account', () async {
    repository.emailAvailable = false;
    final viewModel = createViewModel();

    expect(await register(viewModel), isNull);
    expect(
      viewModel.state.errorMessage,
      'Ya existe una cuenta con este correo',
    );
    expect(repository.registered, isEmpty);
  });

  test('signs up anyway when the availability check fails', () async {
    repository.failAvailability = true;

    expect(await register(createViewModel()), isNotNull);
  });

  test('rejects passwords that do not match', () async {
    final viewModel = createViewModel();

    expect(await register(viewModel, confirmPassword: 'otra12345'), isNull);
    expect(viewModel.state.errorMessage, 'Las contraseñas no coinciden');
  });

  test('one toggle shows both password fields', () {
    final viewModel = createViewModel()..togglePasswordVisibility();

    expect(viewModel.state.isPasswordHidden, isFalse);
  });

  test('signs up with Google and keeps the session', () async {
    final viewModel = createViewModel();

    expect(await viewModel.signUpWithGoogle(), isTrue);
    expect(sessionRepository.saved, isNotNull);
    expect(viewModel.state.isLoading, isFalse);
  });

  test('stays on the sign-up when the user closes the Google picker', () async {
    googleIdTokenProvider.error = const GoogleSignInCancelled();
    final viewModel = createViewModel();

    expect(await viewModel.signUpWithGoogle(), isFalse);
    expect(viewModel.state.errorMessage, isNull);
  });

  test('shows the error when Google rejects the account', () async {
    googleIdTokenProvider.error = const GoogleSignInFailure();
    final viewModel = createViewModel();

    expect(await viewModel.signUpWithGoogle(), isFalse);
    expect(viewModel.state.errorMessage, GoogleSignInFailure.defaultMessage);
  });
}
