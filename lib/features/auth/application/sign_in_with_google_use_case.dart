import 'package:guardian_plus_app/features/auth/domain/auth_repository.dart';
import 'package:guardian_plus_app/features/auth/domain/authenticated_session.dart';
import 'package:guardian_plus_app/features/auth/domain/google_id_token_provider.dart';
import 'package:guardian_plus_app/features/auth/domain/session_repository.dart';

/// Exchanges the Google ID token for a platform session, which is kept like the one of the OTP sign-in.
class SignInWithGoogleUseCase {
  final GoogleIdTokenProvider googleIdTokenProvider;
  final AuthRepository repository;
  final SessionRepository sessionRepository;

  const SignInWithGoogleUseCase({
    required this.googleIdTokenProvider,
    required this.repository,
    required this.sessionRepository,
  });

  /// Returns null when the user closed Google's account picker.
  Future<AuthenticatedSession?> execute() async {
    final String idToken;

    try {
      idToken = await googleIdTokenProvider.requestIdToken();
    } on GoogleSignInCancelled {
      return null;
    }

    final session = await repository.signInWithGoogle(idToken);

    sessionRepository.save(session);

    return session;
  }
}
