/// Keeps the full name typed at sign-up. The platform only stores the
/// credentials, so the profile onboarding reads it from here instead of
/// asking the user again.
abstract interface class SignUpNameRepository {
  String? findFullName(String userAccountId);

  void save({required String userAccountId, required String fullName});

  void remove(String userAccountId);
}
