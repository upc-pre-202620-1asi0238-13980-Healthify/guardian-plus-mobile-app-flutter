import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_summary.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/health_report/health_report_labels.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/health_report/pdf/health_report_pdf.dart';

VitalSignSummary _summary(VitalSignType type, double average, {int outOfRange = 0, StabilityIndex? stability}) =>
    VitalSignSummary(
      type: type,
      averageValue: average,
      minValue: average - 10,
      maxValue: average + 10,
      readingsCount: 12,
      outOfRangeCount: outOfRange,
      stability: stability ?? StabilityIndex.stable,
    );

HealthReport _report(List<VitalSignSummary> summaries) => HealthReport(
  id: 'r1',
  careRecipientProfileId: 'elena',
  reportType: HealthReportType.onDemand,
  periodStart: DateTime(2026, 10, 29),
  periodEnd: DateTime(2026, 11, 4),
  summaries: summaries,
  recurrentAnomaliesCount: 0,
  clinicallyStable: true,
  generatedAt: DateTime(2026, 11, 4, 8, 5),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('writes a period as the prototype does', () {
    expect(periodText(DateTime(2026, 10, 3), DateTime(2026, 10, 9)), '3 – 9 oct 2026');
    expect(periodText(DateTime(2026, 10, 29), DateTime(2026, 11, 4)), '29 oct – 4 nov 2026');
    expect(periodText(DateTime(2025, 12, 29), DateTime(2026, 1, 4)), '29 dic 2025 – 4 ene 2026');
    expect(periodText(DateTime(2026, 10, 9), DateTime(2026, 10, 9)), '9 oct 2026');
    expect(_report(const []).generatedAtLabel, '4 nov 2026 · 08:05');
  });

  test('joins blood pressure into one row and keeps the worse stability', () {
    final rows = _report([
      _summary(VitalSignType.spo2, 97.24),
      _summary(VitalSignType.bpDia, 80, outOfRange: 4, stability: StabilityIndex.recurrent),
      _summary(VitalSignType.hr, 76.34),
      _summary(VitalSignType.bpSys, 121.6, outOfRange: 1, stability: StabilityIndex.unstable),
    ]).summaryRows;

    // The app's usual order, and diastolic never alone
    expect(rows.map((row) => row.type), [VitalSignType.hr, VitalSignType.bpSys, VitalSignType.spo2]);
    expect(rows.first.averageText, '76.3');
    final pressure = rows[1];
    expect(pressure.averageText, '122/80');
    expect(pressure.minText, '112/70');
    expect(pressure.outOfRangeCount, 5);
    expect(pressure.stability, StabilityIndex.recurrent);
  });

  test('draws the record as a one-page PDF named after its period', () async {
    final report = _report([_summary(VitalSignType.hr, 76), _summary(VitalSignType.spo2, 97)]);

    final bytes = await buildHealthReportPdf(
      report: report,
      careRecipientName: 'Elena Rojas',
      metrics: {VitalSignType.hr},
    );

    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length, 1);
    expect(healthReportFileName(report), 'expediente-2026-10-29-2026-11-04.pdf');
  });
}
