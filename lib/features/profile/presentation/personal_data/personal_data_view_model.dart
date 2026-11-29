import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/features/auth/application/get_current_user_account_use_case.dart';
import 'package:guardian_plus_app/features/profile/domain/profile_repository.dart';
import 'package:guardian_plus_app/features/profile/domain/user_profile.dart';

class PersonalDataViewModel extends ChangeNotifier {
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  final ProfileRepository repository;
  final GetCurrentUserAccountUseCase getCurrentUserAccount;
  final String userId;

  PersonalDataViewModel({
    required this.repository,
    required this.getCurrentUserAccount,
    required this.userId,
  });

  UserProfile? _profile;
  String? _email;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

  UserProfile? get profile => _profile;

  /// The account's email (IAM), shown but not editable here; null until it loads or if it fails.
  String? get email => _email;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final email = _loadEmail();

    try {
      _profile = await repository.findUserProfile(userId);
      _email = await email;
    } catch (_) {
      _errorMessage = 'No se pudo cargar tu información personal.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<UserProfile?> save({
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) async {
    final trimmedFirstName = firstName.trim();
    final trimmedLastName = lastName.trim();
    final trimmedPhoneNumber = phoneNumber.trim();

    if (trimmedFirstName.isEmpty ||
        trimmedLastName.isEmpty ||
        trimmedPhoneNumber.isEmpty) {
      _errorMessage = 'Completa todos los campos antes de guardar.';
      _successMessage = null;
      notifyListeners();
      return null;
    }

    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      if (_profile == null) {
        _profile = await repository.createUserProfile(
          userId: userId,
          firstName: trimmedFirstName,
          lastName: trimmedLastName,
          phoneNumber: trimmedPhoneNumber,
        );
      } else {
        final updatedProfile = await repository.updateUserProfile(
          userProfileId: _profile!.id,
          firstName: trimmedFirstName,
          lastName: trimmedLastName,
        );

        _profile = await repository.updateContactInformation(
          userProfileId: updatedProfile.id,
          phoneNumber: trimmedPhoneNumber,
        );
      }

      _successMessage = 'Tus datos se actualizaron correctamente.';

      return _profile;
    } catch (_) {
      _errorMessage = 'No se pudieron guardar los cambios.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // The email is a detail of the page, so failing to get it does not fail the profile
  Future<String?> _loadEmail() async {
    try {
      return (await getCurrentUserAccount.execute()).email;
    } catch (_) {
      return null;
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
