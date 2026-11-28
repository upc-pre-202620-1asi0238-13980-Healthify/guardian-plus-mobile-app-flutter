import 'dart:async';

import 'package:guardian_plus_app/features/auth/domain/sign_up_name_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesSignUpNameRepository implements SignUpNameRepository {
  static const _keyPrefix = 'guardian_sign_up_full_name_';

  final SharedPreferences preferences;

  const SharedPreferencesSignUpNameRepository({required this.preferences});

  @override
  String? findFullName(String userAccountId) {
    return preferences.getString('$_keyPrefix$userAccountId');
  }

  @override
  void save({required String userAccountId, required String fullName}) {
    unawaited(preferences.setString('$_keyPrefix$userAccountId', fullName));
  }

  @override
  void remove(String userAccountId) {
    unawaited(preferences.remove('$_keyPrefix$userAccountId'));
  }
}
