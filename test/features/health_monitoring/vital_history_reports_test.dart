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
          // The Health page loads it when "Historial" opens
          viewModel: getIt<VitalHistoryViewModel>()..load(),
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
          // The Health page loads it when "Historial" opens
          viewModel: getIt<VitalHistoryViewModel>()..load(),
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

  testWidgets('"Reporte semanal" shows the week the platform compiled on Sunday', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    platform
      ..addReport(
        type: 'WEEKLY_AUTOMATIC',
        start: DateTime(today.year, today.month, today.day - 8),
        end: DateTime(today.year, today.month, today.day - 2),
        signs: {
          'HR': (74, 0, 'STABLE'),
          'BP_SYS': (128, 4, 'RECURRENT'),
          'BP_DIA': (82, 0, 'STABLE'),
          'SPO2': (93, 2, 'UNSTABLE'),
        },
        generatedAt: DateTime(today.year, today.month, today.day - 1, 0, 5),
      )
      ..alertsTriggered = 3
      ..medicationDoses = (due: 20, confirmed: 18);
    await openHistory(tester);

    await tester.tap(find.text('Reporte semanal'));
    await tester.pumpAndSettle();

    // Nothing new was compiled: Sunday's report covers the last week
    expect(platform.requests.where((request) => request.method == 'POST'), isEmpty);
    expect(find.text('Elena Rojas · ${_period(today.day - 8, today.day - 2, today)}'), findsOneWidget);
    // 28 readings, 6 of them out of range
    expect(find.text('79%'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('90%'), findsOneWidget);
    expect(find.text('medicación'), findsOneWidget);

    // Most worrying first
    final titles = ['Presión arterial', 'Saturación O₂', 'Frecuencia cardíaca'];
    final tops = [for (final title in titles) tester.getTopLeft(find.text(title)).dy];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.text('4 anomalías esta semana'), findsOneWidget);
    expect(find.text('Sin anomalías esta semana'), findsOneWidget);
    expect(find.text('Parámetro recurrente detectado'), findsOneWidget);
    expect(
      find.text(
        'Presión arterial superó el umbral en 4 ocasiones. Se recomienda revisión médica preventiva con cardiología.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Generado automáticamente el'), findsOneWidget);
  });

  testWidgets('"Reporte semanal" compiles the last seven days when Sunday\'s report is missing', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    platform
      ..addReading('HR', 70, today.add(const Duration(hours: 9)))
      ..addReading('HR', 76, today.subtract(const Duration(days: 3)))
      // Before the week, so it is not compiled
      ..addReading('HR', 150, today.subtract(const Duration(days: 9)))
      ..alertsTriggered = null
      ..medicationDoses = (due: 0, confirmed: 0);
    await openHistory(tester);

    await tester.tap(find.text('Reporte semanal'));
    await tester.pumpAndSettle();

    final compile = platform.requests.singleWhere((request) => request.method == 'POST');
    expect(compile.body, contains('"periodStart":"${_iso(DateTime(today.year, today.month, today.day - 6))}"'));
    expect(compile.body, contains('"periodEnd":"${_iso(today)}"'));
    expect(find.text('100%'), findsOneWidget);
    // The alerts could not be read and no dose was due: both read "--"
    expect(find.text('--'), findsNWidgets(2));
    expect(find.text('sin tomas programadas'), findsOneWidget);
    expect(find.text('Parámetro recurrente detectado'), findsNothing);
    expect(find.textContaining('Generado a pedido el'), findsOneWidget);
  });

  testWidgets('"Reporte semanal" explains a week without readings', (tester) async {
    await openHistory(tester);

    await tester.tap(find.text('Reporte semanal'));
    await tester.pumpAndSettle();

    expect(find.text('No hay lecturas de signos vitales en el período seleccionado'), findsOneWidget);
    expect(find.text('Comportamiento por parámetro'.toUpperCase()), findsNothing);
  });
}

String _iso(DateTime day) => day.toIso8601String().substring(0, 10);

// The sheet's period line, for days of the current month or the one before
String _period(int startDay, int endDay, DateTime today) {
  const months = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'set', 'oct', 'nov', 'dic'];
  final start = DateTime(today.year, today.month, startDay);
  final end = DateTime(today.year, today.month, endDay);
  if (start.month == end.month) return '${start.day} – ${end.day} ${months[end.month - 1]} ${end.year}';
  final head = '${start.day} ${months[start.month - 1]}';
  return start.year == end.year
      ? '$head – ${end.day} ${months[end.month - 1]} ${end.year}'
      : '$head ${start.year} – ${end.day} ${months[end.month - 1]} ${end.year}';
}
