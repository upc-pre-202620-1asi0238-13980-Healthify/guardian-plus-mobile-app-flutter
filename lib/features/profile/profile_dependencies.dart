import 'package:get_it/get_it.dart';
import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/auth/application/get_current_user_account_use_case.dart';
import 'package:guardian_plus_app/features/auth/domain/session_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/sign_up_name_repository.dart';
import 'package:guardian_plus_app/features/profile/application/complete_onboarding_use_case.dart';
import 'package:guardian_plus_app/features/profile/application/load_care_context_use_case.dart';
import 'package:guardian_plus_app/features/profile/domain/profile_repository.dart';
import 'package:guardian_plus_app/features/profile/infrastructure/remote/profile_api.dart';
import 'package:guardian_plus_app/features/profile/infrastructure/repositories/profile_repository_impl.dart';
import 'package:guardian_plus_app/features/profile/presentation/onboarding/onboarding_viewmodel.dart';
import 'package:guardian_plus_app/features/profile/application/profile_preferences_controller.dart';

void setupProfile(GetIt getIt) {
  getIt.registerLazySingleton<ProfileApi>(
    () => ProfileApi(client: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(api: getIt<ProfileApi>()),
  );

  getIt.registerLazySingleton<LoadCareContextUseCase>(
    () => LoadCareContextUseCase(
      sessionRepository: getIt<SessionRepository>(),
      getCurrentUserAccount: getIt<GetCurrentUserAccountUseCase>(),
      profileRepository: getIt<ProfileRepository>(),
      careContextStore: getIt<CareContextStore>(),
      signUpNameRepository: getIt<SignUpNameRepository>(),
    ),
  );

  getIt.registerLazySingleton<CompleteOnboardingUseCase>(
    () => CompleteOnboardingUseCase(
      profileRepository: getIt<ProfileRepository>(),
      loadCareContext: getIt<LoadCareContextUseCase>(),
    ),
  );

  getIt.registerFactory<OnboardingViewModel>(
    () => OnboardingViewModel(
      completeOnboarding: getIt<CompleteOnboardingUseCase>(),
    ),
  );

  getIt.registerLazySingleton<ProfilePreferencesController>(
    () => ProfilePreferencesController(repository: getIt<ProfileRepository>()),
  );
}
