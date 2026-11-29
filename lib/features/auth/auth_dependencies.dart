import 'package:get_it/get_it.dart';
import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/auth/application/get_current_user_account_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/get_email_availability_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/login_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/logout_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/register_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/resend_email_verification_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/request_password_reset_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/resend_otp_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/reset_password_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/sign_in_with_google_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/verify_email_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/verify_otp_use_case.dart';
import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/google_id_token_provider.dart';
import 'package:guardian_plus_app/features/auth/domain/session_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/sign_up_name_repository.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/google/google_sign_in_id_token_provider.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/local/shared_preferences_session_repository.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/local/shared_preferences_sign_up_name_repository.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/remote/auth_api.dart';
import 'package:guardian_plus_app/features/auth/infrastructure/repositories/auth_repository_impl.dart';
import 'package:guardian_plus_app/features/auth/presentation/login_viewmodel.dart';
import 'package:guardian_plus_app/features/auth/presentation/otp/otp_verification_view_model.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/forgot_password_view_model.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/reset_password_view_model.dart';
import 'package:guardian_plus_app/features/auth/presentation/register/register_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void setupAuth(GetIt getIt, {required SharedPreferences preferences}) {
  getIt.registerLazySingleton<SessionRepository>(
    () => SharedPreferencesSessionRepository(preferences: preferences),
  );

  getIt.registerLazySingleton<SignUpNameRepository>(
    () => SharedPreferencesSignUpNameRepository(preferences: preferences),
  );

  getIt.registerLazySingleton<AuthApi>(
    () => AuthApi(apiClient: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(api: getIt<AuthApi>()),
  );

  getIt.registerLazySingleton<GoogleIdTokenProvider>(
    () => GoogleSignInIdTokenProvider(),
  );

  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<RegisterUseCase>(
    () => RegisterUseCase(
      repository: getIt<AuthRepository>(),
      signUpNameRepository: getIt<SignUpNameRepository>(),
    ),
  );

  getIt.registerLazySingleton<VerifyOtpUseCase>(
    () => VerifyOtpUseCase(
      repository: getIt<AuthRepository>(),
      sessionRepository: getIt<SessionRepository>(),
    ),
  );

  getIt.registerLazySingleton<ResendOtpUseCase>(
    () => ResendOtpUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<VerifyEmailUseCase>(
    () => VerifyEmailUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<ResendEmailVerificationUseCase>(
    () => ResendEmailVerificationUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<GetCurrentUserAccountUseCase>(
    () => GetCurrentUserAccountUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<GetEmailAvailabilityUseCase>(
    () => GetEmailAvailabilityUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<RequestPasswordResetUseCase>(
    () => RequestPasswordResetUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<ResetPasswordUseCase>(
    () => ResetPasswordUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<SignInWithGoogleUseCase>(
    () => SignInWithGoogleUseCase(
      googleIdTokenProvider: getIt<GoogleIdTokenProvider>(),
      repository: getIt<AuthRepository>(),
      sessionRepository: getIt<SessionRepository>(),
    ),
  );

  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(
      careContextStore: getIt<CareContextStore>(),
      sessionRepository: getIt<SessionRepository>(),
    ),
  );

  getIt.registerFactory<LoginViewmodel>(
    () => LoginViewmodel(
      loginUseCase: getIt<LoginUseCase>(),
      signInWithGoogleUseCase: getIt<SignInWithGoogleUseCase>(),
    ),
  );

  getIt.registerFactory<RegisterViewmodel>(
    () => RegisterViewmodel(
      registerUseCase: getIt<RegisterUseCase>(),
      getEmailAvailability: getIt<GetEmailAvailabilityUseCase>(),
      signInWithGoogleUseCase: getIt<SignInWithGoogleUseCase>(),
    ),
  );

  getIt.registerFactory<OtpVerificationViewModel>(
    () => OtpVerificationViewModel(
      verifyEmail: getIt<VerifyEmailUseCase>(),
      verifyOtp: getIt<VerifyOtpUseCase>(),
      resendEmailVerification: getIt<ResendEmailVerificationUseCase>(),
      resendOtp: getIt<ResendOtpUseCase>(),
    ),
  );

  getIt.registerFactory<ForgotPasswordViewModel>(
    () => ForgotPasswordViewModel(
      requestPasswordReset: getIt<RequestPasswordResetUseCase>(),
    ),
  );

  getIt.registerFactory<ResetPasswordViewModel>(
    () => ResetPasswordViewModel(resetPassword: getIt<ResetPasswordUseCase>()),
  );
}
