import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/generate_health_report_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/get_health_reports_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/no_readings_in_period_exception.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_summary.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';

import 'fake_platform.dart';

void main() {
  late FakePlatform platform;

  setUp(() {
    platform = FakePlatform()..install();
  });

  tearDown(() => getIt.reset());

  final start = DateTime(2026, 11, 23);
  final end = DateTime(2026, 11, 29);

  Future<HealthReport> generate() => getIt<GenerateHealthReportUseCase>().execute(
    careRecipientProfileId: careRecipientId,
    generatedByUserId: 'maria',
    periodStart: start,
    periodEnd: end,
  );

  test('compiles a period on the platform and maps every sign it knows', () async {
    platform
      ..addReading('HR', 70, DateTime(2026, 11, 24, 9))
      ..addReading('HR', 120, DateTime(2026, 11, 25, 9))
      ..addReading('SPO2', 97, DateTime(2026, 11, 25, 9))
      // Outside the period, so it is not compiled
      ..addReading('HR', 200, DateTime(2026, 11, 30, 9));

    final report = await generate();

    final body = jsonDecode(platform.requests.last.body);
    expect(body, {
      'careRecipientProfileId': careRecipientId,
      'generatedByUserId': 'maria',
      'periodStart': '2026-11-23',
      'periodEnd': '2026-11-29',
    });
    expect(report.reportType, HealthReportType.onDemand);
    expect(report.periodStart, start);
    expect(report.periodEnd, end);
    expect(report[VitalSignType.hr]?.averageValue, 95);
    expect(report[VitalSignType.hr]?.outOfRangeCount, 1);
    expect(report[VitalSignType.hr]?.stability, StabilityIndex.unstable);
    expect(report[VitalSignType.spo2]?.stability, StabilityIndex.stable);
    expect(report.readingsCount, 3);
    expect(report.outOfRangeCount, 1);
    expect(report.clinicallyStable, isFalse);
  });

  test('tells a period without readings apart from other failures', () async {
    await expectLater(generate(), throwsA(isA<NoReadingsInPeriodException>()));

    platform.platformDown = true;
    await expectLater(generate(), throwsA(isNot(isA<NoReadingsInPeriodException>())));
  });

  test('lists the reports newest first', () async {
    platform
      ..addReport(
        type: 'WEEKLY_AUTOMATIC',
        start: DateTime(2026, 11, 16),
        end: DateTime(2026, 11, 22),
        signs: {'HR': (72, 0, 'STABLE')},
        generatedAt: DateTime(2026, 11, 23, 0, 5),
      )
      ..addReport(
        type: 'WEEKLY_AUTOMATIC',
        start: DateTime(2026, 11, 23),
        end: DateTime(2026, 11, 29),
        // A sign the app does not know yet is left out
        signs: {'HR': (74, 0, 'STABLE'), 'GLUCOSE': (95, 0, 'STABLE')},
        generatedAt: DateTime(2026, 11, 30, 0, 5),
      );

    final reports = await getIt<GetHealthReportsUseCase>().execute(careRecipientId);

    expect(reports.map((report) => report.periodEnd), [DateTime(2026, 11, 29), DateTime(2026, 11, 22)]);
    expect(reports.first.reportType, HealthReportType.weeklyAutomatic);
    expect(reports.first.summaries.map((summary) => summary.type), [VitalSignType.hr]);
  });
}
