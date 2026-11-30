/// The account a still valid session token names no longer exists on the platform (e.g. its data was reset), so
/// the session can never be used again.
class UserAccountNotFoundException implements Exception {
  final String message;

  const new(this.message);

  @override
  String toString() => message;
}
