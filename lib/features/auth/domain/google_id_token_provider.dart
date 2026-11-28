/// The user closed Google's account picker; not an error worth showing.
class GoogleSignInCancelled implements Exception {
  const GoogleSignInCancelled();
}

/// Google could not give an ID token, so the user cannot sign in with it.
class GoogleSignInFailure implements Exception {
  static const defaultMessage = 'No se pudo iniciar sesión con Google';

  final String message;

  const GoogleSignInFailure([this.message = defaultMessage]);

  @override
  String toString() => message;
}

/// Asks Google for an ID token of the account the user picks. Its audience is
/// the platform's Web client, so the platform can verify it.
abstract interface class GoogleIdTokenProvider {
  /// Throws [GoogleSignInCancelled] when the user closes the account picker and
  /// [GoogleSignInFailure] when Google gives no ID token.
  Future<String> requestIdToken();
}
