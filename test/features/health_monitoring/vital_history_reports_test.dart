import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/vital_history_page.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/vital_history_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';

import 'fake_platform.dart';

void main() {
  late FakePlatform platform;
  late List<({HealthReport report, String careRecipientName, Set<VitalSignType>? metrics})> shared;

  setUp(() {
    platform = FakePlatform()..install();
    shared = [];
  });

  tearDown(() => getIt.reset());

  Future<void> openHistory(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: GuardianTheme.light(),
      home: Scaffold(
        body: VitalHistoryPage(
          viewModel: getIt<VitalHistoryViewModel>(),
          shareReport: ({required report, required careRecipientName, metrics}) async {
            shared.add((report: report, careRecipientName: careRecipientName, metrics: metrics));
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('"Exportar PDF" compiles the chosen days and shares only the chosen signs', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 9);
    platform
      ..addReading('HR', 72, today.subtract(const Duration(days: 20)))
      ..addReading('SPO2', 97, today.subtract(const Duration(days: 20)));
    await openHistory(tester);

    await tester.tap(find.text('Exportar PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Exportar expediente'), findsOneWidget);
    expect(find.text('Elena Rojas · Signos vitales'), findsOneWidget);

    // The last week has no readings: the platform says so and the sheet marks it, staying open
    await tester.tap(find.text('Últimos 7 días'));
    await tester.pump();
    await tester.ensureVisible(find.text('Generar y exportar PDF'));
    await tester.tap(find.text('Generar y exportar PDF'));
    await tester.pumpAndSettle();
    expect(find.textContaining('sin datos'), findsOneWidget);
    expect(find.text('No hay lecturas de signos vitales en el período seleccionado'), findsOneWidget);
    expect(shared, isEmpty);

    // The month has them; Saturación is left out of the PDF
    await tester.ensureVisible(find.text('Últimos 30 días'));
    await tester.tap(find.text('Últimos 30 días'));
    await tester.ensureVisible(find.text('Saturación O₂'));
    await tester.tap(find.text('Saturación O₂'));
    await tester.pump();
    await tester.ensureVisible(find.text('Generar y exportar PDF'));
    await tester.tap(find.text('Generar y exportar PDF'));
    await tester.pumpAndSettle();

    expect(find.text('Exportar expediente'), findsNothing);
    expect(shared, hasLength(1));
    final export = shared.single;
    expect(export.careRecipientName, 'Elena Rojas');
    expect(export.report.periodEnd, DateTime(now.year, now.month, now.day));
    expect(export.report.periodStart, DateTime(now.year, now.month, now.day - 29));
    expect(export.report[VitalSignType.hr]?.averageValue, 72);
    expect(export.metrics, isNot(contains(VitalSignType.spo2)));
    expect(export.metrics, contains(VitalSignType.hr));
  });

  testWidgets('"Exportar PDF" tells when the PDF could not be made', (tester) async {
    platform.addReading('HR', 72, DateTime.now().subtract(const Duration(hours: 1)));
    tester.view.physicalSize = const Size(1080, 2600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: GuardianTheme.light(),
      home: Scaffold(
        body: VitalHistoryPage(
          viewModel: getIt<VitalHistoryViewModel>(),
          shareReport: ({required report, required careRecipientName, metrics}) async => throw StateError('disk'),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Exportar PDF'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Generar y exportar PDF'));
    await tester.tap(find.text('Generar y exportar PDF'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo crear el PDF'), findsOneWidget);
  });
}
