import 'package:google_sign_in/google_sign_in.dart';
import 'package:guardian_plus_app/features/auth/domain/google_id_token_provider.dart';

/// Web OAuth client of the Google Cloud project: the audience of the Google ID token the platform verifies.
/// It is not a secret; `--dart-define=GOOGLE_WEB_CLIENT_ID=...` overrides it for another project.
const googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '556610755211-sjdc401n0439d2psvngt2d7bqenmg97g.apps.googleusercontent.com',
);

class GoogleSignInIdTokenProvider implements GoogleIdTokenProvider {
  final GoogleSignIn googleSignIn;

  GoogleSignInIdTokenProvider({GoogleSignIn? googleSignIn})
    : googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  Future<void>? _initialization;

  @override
  Future<String> requestIdToken() async {
    try {
      await _initialize();

      final account = await googleSignIn.authenticate();
      final idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw const GoogleSignInFailure();
      }

      return idToken;
    } on GoogleSignInException catch (error) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          throw const GoogleSignInCancelled();
        default:
          throw const GoogleSignInFailure();
      }
    }
  }

  // Done once; a failed attempt is retried on the next sign-in
  Future<void> _initialize() async {
    try {
      await (_initialization ??= googleSignIn.initialize(
        serverClientId: googleWebClientId,
      ));
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }
}
