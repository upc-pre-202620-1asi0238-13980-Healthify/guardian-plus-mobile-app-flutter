/// An IAM account: who signs in. The person's name and phone live in their profile.
class UserAccount {
  final String id;
  final String email;

  const UserAccount({required this.id, required this.email});
}
