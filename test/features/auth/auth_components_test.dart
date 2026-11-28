import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/features/auth/presentation/common/auth_components.dart';

void main() {
  test('masks the local part of the email', () {
    expect(maskEmail('maria@correo.com'), 'ma••••@correo.com');
    expect(maskEmail('al@correo.com'), 'a••••@correo.com');
    expect(maskEmail('sin-arroba'), 'sin-arroba');
  });

  test('validates email addresses', () {
    expect(isValidEmail(' maria@correo.com '), isTrue);
    expect(isValidEmail('maria@correo'), isFalse);
    expect(isValidEmail('maria correo.com'), isFalse);
  });
}
