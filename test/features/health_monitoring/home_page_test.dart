import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/upcoming/upcoming_routines_view_model.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/home_page.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/live_vitals/live_vitals_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';

import 'fake_platform.dart';

void main() {
  late FakePlatform platform;

  setUp(() {
    platform = FakePlatform()..install();
  });

  tearDown(() => getIt.reset());

  Widget app({
    VoidCallback? onSeeVitals,
    VoidCallback? onSeeSchedule,
    VoidCallback? onLogout,
    Future<void> Function()? onProfileTap,
  }) => MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: GuardianTheme.light(),
    home: HomePage(
      viewModel: getIt<LiveVitalsViewModel>(),
      upcomingViewModel: getIt<UpcomingRoutinesViewModel>(),
      onSeeVitalsTap: onSeeVitals ?? () {},
      onSeeScheduleTap: onSeeSchedule ?? () {},
      onAlertsTap: () {},
      onLogout: onLogout ?? () {},
      onProfileTap: onProfileTap,
    ),
  );

  testWidgets(
    'the dashboard shows the live vitals and turns orange when one leaves its range',
    (tester) async {
      platform.wearables.add({
        'id': 'w1',
        'careRecipientProfileId': careRecipientId,
        'serialNumber': 'GP-ESP32-S3-0001',
        'deviceType': 'WRISTBAND',
        'linkedAt': '2026-10-01T10:00:00Z',
      });

      var seeVitals = 0;

      await tester.pumpWidget(app(onSeeVitals: () => seeVitals++));

      await tester.pumpAndSettle();

      expect(find.text('Todo bajo control'), findsOneWidget);
      expect(find.text('Elena está bien'), findsOneWidget);
      expect(find.text('ESTADO ACTUAL · EN LÍNEA'), findsOneWidget);
      expect(find.text('Pulsera conectada'), findsOneWidget);
      expect(find.text('78'), findsOneWidget);
      expect(find.text('118/76'), findsOneWidget);
      expect(find.text('36.6'), findsOneWidget);

      await tester.tap(find.text('Ver detalle'));

      expect(seeVitals, 1);

      // The next auto refresh brings a heart rate above its range.
      platform.heartRate = 130;

      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(find.text('Revisa a Elena'), findsOneWidget);
      expect(find.text('Elena necesita atención'), findsOneWidget);
      expect(find.text('En observación'), findsOneWidget);
    },
  );

  testWidgets(
    'without a wristband the dashboard links one by its serial number',
    (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.text('Sin pulsera vinculada'), findsOneWidget);

      await tester.tap(find.text('Vincular'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vincular dispositivo'));
      await tester.pumpAndSettle();

      expect(
        find.text('Ingresa el número de serie del dispositivo'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), ' GP-ESP32-S3-0002 ');

      await tester.tap(find.text('Vincular dispositivo'));
      await tester.pumpAndSettle();

      expect(platform.wearables.single['serialNumber'], 'GP-ESP32-S3-0002');

      expect(platform.wearables.single['deviceType'], 'WRISTBAND');

      expect(find.text('Dispositivo vinculado'), findsOneWidget);

      expect(find.text('Pulsera conectada'), findsOneWidget);
    },
  );

  testWidgets('the linked wristband opens its details and can be unlinked', (tester) async {
    platform.wearables.add({
      'id': 'w1',
      'careRecipientProfileId': careRecipientId,
      'serialNumber': 'GP-ESP32-S3-0100',
      'deviceType': 'WRISTBAND',
      'linkedAt': '2026-10-06T07:00:36Z',
    });

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pulsera conectada'));
    await tester.pumpAndSettle();

    expect(find.text('Guardian+ Band'), findsNWidgets(2));

    expect(find.text('GP-ESP32-S3-0100'), findsOneWidget);

    expect(find.text('Vinculada a Elena Rojas'), findsOneWidget);

    // Cancelling the confirmation keeps the device linked
    await tester.ensureVisible(find.text('Desvincular pulsera'));
    await tester.tap(find.text('Desvincular pulsera'));
    await tester.pumpAndSettle();
    expect(find.text('¿Desvincular la pulsera?'), findsOneWidget);
    expect(find.textContaining('desde GP-ESP32-S3-0100'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(platform.requests.where((request) => request.method == 'DELETE'), isEmpty);
    expect(platform.wearables, hasLength(1));

    await tester.tap(find.text('Desvincular pulsera'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desvincular'));
    await tester.pumpAndSettle();

    expect(
      platform.requests.where((request) => request.method == 'DELETE').single.url.path,
      '/api/v1/wearable-devices/w1',
    );
    expect(platform.wearables, isEmpty);
    expect(find.text('Pulsera desvinculada'), findsOneWidget);
    expect(find.text('Sin dispositivo vinculado'), findsOneWidget);
  });

  testWidgets('a failed unlink keeps the wristband and says why', (tester) async {
    platform.wearables.add({
      'id': 'w1',
      'careRecipientProfileId': careRecipientId,
      'serialNumber': 'GP-ESP32-S3-0100',
      'deviceType': 'WRISTBAND',
      'linkedAt': '2026-10-06T07:00:36Z',
    });
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pulsera conectada'));
    await tester.pumpAndSettle();

    platform.platformDown = true;
    await tester.ensureVisible(find.text('Desvincular pulsera'));
    await tester.tap(find.text('Desvincular pulsera'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desvincular'));
    await tester.pumpAndSettle();

    expect(find.text('Servicio no disponible'), findsOneWidget);
    expect(find.text('GP-ESP32-S3-0100'), findsOneWidget);
    expect(platform.wearables, hasLength(1));
  });

  testWidgets("'Lo próximo' shows today's next routine and progress from Care Routines", (tester) async {
    platform
      ..addReminder(type: 'MEDICATION', title: 'Metformina', hour: 0, status: 'CONFIRMED', dosage: '850 mg')
      ..addReminder(type: 'MEDICATION', title: 'Losartán', hour: 23, minute: 59, dosage: '50 mg')
      // Hydration follows its own plan, so it neither comes next nor counts towards the day
      ..addReminder(type: 'HYDRATION', title: 'Agua', hour: 23, minute: 58);
    var seeSchedule = 0;

    await tester.pumpWidget(app(onSeeSchedule: () => seeSchedule++));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('1 de 2 rutinas completadas'), 200);

    expect(find.text('Lo próximo'), findsOneWidget);
    expect(find.textContaining('Losartán'), findsOneWidget);
    expect(find.textContaining('23:59'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    // Nothing of the old static card is left
    expect(find.textContaining('Losartán 50 mg · 1 tableta'), findsNothing);
    expect(find.text('3 de 4 rutinas completadas'), findsNothing);
    final reminderRequest = platform.requests.lastWhere(
      (request) => request.url.path == '/api/v1/reminders/citizen/$careRecipientId',
    );
    expect(reminderRequest.url.queryParameters.keys, containsAll(['from', 'to']));

    await tester.tap(find.text('Ver agenda'));
    expect(seeSchedule, 1);
  });

  testWidgets("'Lo próximo' says when the day has no routines", (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Sin rutinas para hoy'), 200);

    expect(find.text('Sin rutinas para hoy'), findsOneWidget);
    expect(find.textContaining('rutinas completadas'), findsNothing);
  });

  testWidgets("'Lo próximo' says when every routine of the day is done", (tester) async {
    platform.addReminder(type: 'PHYSICAL_ACTIVITY', title: 'Caminata', hour: 0, status: 'CONFIRMED');

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('No quedan rutinas pendientes hoy'), 200);

    expect(find.text('1 de 1 rutinas completadas'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('the avatar opens the profile entry point', (tester) async {
    var profileOpens = 0;
    var logouts = 0;

    await tester.pumpWidget(
      app(
        onLogout: () => logouts++,
        onProfileTap: () async {
          profileOpens++;
        },
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cuenta'));

    await tester.pumpAndSettle();

    expect(profileOpens, 1);

    // Opening the account/profile must not sign the user out directly.
    expect(logouts, 0);
  });

  testWidgets('a platform that cannot be reached offers to try again', (
    tester,
  ) async {
    platform.platformDown = true;

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Servicio no disponible'), findsOneWidget);

    platform.platformDown = false;

    await tester.tap(find.text('Reintentar'));

    await tester.pumpAndSettle();

    expect(find.text('Elena está bien'), findsOneWidget);
  });
}
