import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/auth/application/resend_email_verification_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/resend_otp_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/verify_email_use_case.dart';
import 'package:guardian_plus_app/features/auth/application/verify_otp_use_case.dart';
import 'package:guardian_plus_app/features/auth/domain/authenticated_session.dart';
import 'package:guardian_plus_app/features/auth/domain/otp_purpose.dart';
import 'package:guardian_plus_app/features/auth/domain/session_repository.dart';
import 'package:guardian_plus_app/features/auth/presentation/otp/otp_verification_page.dart';
import 'package:guardian_plus_app/features/auth/presentation/otp/otp_verification_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';

import 'fakes.dart';

class _MemorySessionRepository implements SessionRepository {
  AuthenticatedSession? session;

  @override
  AuthenticatedSession? currentSession() => session;

  @override
  void save(AuthenticatedSession session) => this.session = session;

  @override
  void clear() => session = null;
}

void main() {
  setUp(() {
    final repository = FakeAuthRepository();

    getIt.registerFactory<OtpVerificationViewModel>(
      () => OtpVerificationViewModel(
        verifyEmail: VerifyEmailUseCase(repository: repository),
        verifyOtp: VerifyOtpUseCase(
          repository: repository,
          sessionRepository: _MemorySessionRepository(),
        ),
        resendEmailVerification: ResendEmailVerificationUseCase(
          repository: repository,
        ),
        resendOtp: ResendOtpUseCase(repository: repository),
      ),
    );
  });

  tearDown(() => getIt.reset());

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OtpVerificationPage(
          userAccountId: 'account-1',
          email: 'maria@correo.com',
          purpose: OtpPurpose.emailVerification,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('shows the masked email, the countdown and the expiry', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Código de verificación'), findsOneWidget);
    expect(find.textContaining('ma••••@correo.com'), findsOneWidget);
    expect(find.textContaining('Reenviar código en 0:30'), findsOneWidget);
    expect(find.textContaining('10 minutos'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('0:29'), findsOneWidget);
  });

  testWidgets('enables the button once the six digits are typed', (
    tester,
  ) async {
    await pumpPage(tester);

    FilledButton button() =>
        tester.widget<FilledButton>(find.byType(FilledButton));

    expect(button().onPressed, isNull);

    await tester.enterText(find.byType(TextField), '12a3456');
    await tester.pump();

    expect(find.text('6'), findsOneWidget);
    expect(button().onPressed, isNotNull);
  });

  testWidgets('offers a new code after the cooldown', (tester) async {
    await pumpPage(tester);

    await tester.pump(const Duration(seconds: 31));

    expect(find.text('Reenviar código'), findsOneWidget);
  });
}
