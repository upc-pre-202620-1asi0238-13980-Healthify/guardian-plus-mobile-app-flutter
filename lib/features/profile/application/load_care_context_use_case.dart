import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/auth/application/get_current_user_account_use_case.dart';
import 'package:guardian_plus_app/features/auth/domain/session_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/sign_up_name_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/user_account_not_found_exception.dart';
import 'package:guardian_plus_app/features/profile/application/care_context_load.dart';
import 'package:guardian_plus_app/features/profile/domain/profile_repository.dart';

class LoadCareContextUseCase {
  final SessionRepository sessionRepository;
  final GetCurrentUserAccountUseCase getCurrentUserAccount;
  final ProfileRepository profileRepository;
  final CareContextStore careContextStore;
  final SignUpNameRepository signUpNameRepository;

  const LoadCareContextUseCase({
    required this.sessionRepository,
    required this.getCurrentUserAccount,
    required this.profileRepository,
    required this.careContextStore,
    required this.signUpNameRepository,
  });

  Future<CareContextLoad> execute() async {
    final session = sessionRepository.currentSession();

    if (session == null) {
      throw StateError('No hay una sesión autenticada activa.');
    }

    // The platform says whose the token is; an invalid one ends the session
    final String userAccountId;
    try {
      userAccountId = (await getCurrentUserAccount.execute()).id;
    } on UserAccountNotFoundException {
      // A valid token of an account that is gone: the session is useless
      careContextStore.clear();
      sessionRepository.clear();
      return const CareContextSessionEnded();
    }

    final userProfile = await profileRepository.findUserProfile(userAccountId);

    final relationships = await profileRepository.getCareRelationships(
      userAccountId,
    );

    final activeRelationships = relationships
        .where((relationship) => relationship.active)
        .toList();

    final relationship = activeRelationships.isEmpty
        ? null
        : activeRelationships.first;

    final careRecipient = relationship == null
        ? null
        : await profileRepository.getCareRecipient(
            relationship.careRecipientProfileId,
          );

    if (userProfile != null) {
      // The profile has the name now; the one typed at sign-up is no longer needed
      signUpNameRepository.remove(userAccountId);
    }

    if (userProfile == null || careRecipient == null) {
      return CareContextOnboardingRequired(
        userAccountId: userAccountId,
        needsUserProfile: userProfile == null,
        needsCareRecipient: careRecipient == null,
        suggestedFullName: userProfile == null
            ? signUpNameRepository.findFullName(userAccountId)
            : null,
      );
    }

    final careContext = CareContext(
      userAccountId: userAccountId,
      userFullName: userProfile.fullName,
      careRecipientProfileId: careRecipient.id,
      careRecipientName: careRecipient.fullName,
      callNumber: null,
    );

    careContextStore.save(careContext);

    return CareContextReady(careContext);
  }
}
