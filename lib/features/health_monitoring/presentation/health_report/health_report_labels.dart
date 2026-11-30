import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_summary.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/vital_filter.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/vital_signs_labels.dart';

// Shared by the report sheets and the PDF, so both read the same

// Peruvian Spanish abbreviations, lowercase and without the dot, as the prototype writes them
const _months = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'set', 'oct', 'nov', 'dic'];

String _dayMonth(DateTime date) => '${date.day} ${_months[date.month - 1]}';

String _dayMonthYear(DateTime date) => '${_dayMonth(date)} ${date.year}';

/// "3 – 9 oct 2026", "29 oct – 4 nov 2026", or "9 oct 2026" for a single day.
String periodText(DateTime start, DateTime end) {
  if (start.year == end.year && start.month == end.month && start.day == end.day) return _dayMonthYear(end);
  if (start.year == end.year && start.month == end.month) return '${start.day} – ${_dayMonthYear(end)}';
  if (start.year == end.year) return '${_dayMonth(start)} – ${_dayMonthYear(end)}';
  return '${_dayMonthYear(start)} – ${_dayMonthYear(end)}';
}

extension HealthReportLabels on HealthReport {
  String get periodLabel => periodText(periodStart, periodEnd);

  /// "30 nov 2026 · 08:05", on the phone's clock.
  String get generatedAtLabel {
    final at = generatedAt.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${_dayMonthYear(at)} · ${twoDigits(at.hour)}:${twoDigits(at.minute)}';
  }

  /// One row per sign the app shows, in its usual order; blood pressure joins its two halves into "118/76".
  List<SummaryRow> get summaryRows => [
    for (final type in displayedVitalTypes)
      if (this[type] case final summary?)
        _rowOf(summary, type == VitalSignType.bpSys ? this[VitalSignType.bpDia] : null),
  ];
}

extension HealthReportTypeLabels on HealthReportType {
  String get label => switch (this) {
    HealthReportType.onDemand => 'A pedido',
    HealthReportType.weeklyAutomatic => 'Semanal',
  };
}

extension StabilityIndexLabels on StabilityIndex {
  String get label => switch (this) {
    StabilityIndex.stable => 'Estable',
    StabilityIndex.unstable => 'Inestable',
    StabilityIndex.recurrent => 'Recurrente',
  };
}

/// One sign of a report as it is shown.
class SummaryRow {
  final VitalSignType type;
  final String averageText;
  final String minText;
  final String maxText;
  final int readingsCount;
  final int outOfRangeCount;
  final StabilityIndex stability;

  const new({
    required this.type,
    required this.averageText,
    required this.minText,
    required this.maxText,
    required this.readingsCount,
    required this.outOfRangeCount,
    required this.stability,
  });
}

SummaryRow _rowOf(VitalSignSummary summary, VitalSignSummary? diastolic) {
  final type = summary.type;
  if (diastolic == null) {
    return SummaryRow(
      type: type,
      // One decimal, as the history average: 76.3 lpm says more than 76 over a period
      averageText: summary.averageValue.toStringAsFixed(1),
      minText: type.format(summary.minValue),
      maxText: type.format(summary.maxValue),
      readingsCount: summary.readingsCount,
      outOfRangeCount: summary.outOfRangeCount,
      stability: summary.stability,
    );
  }
  return SummaryRow(
    type: type,
    averageText: '${type.format(summary.averageValue)}/${type.format(diastolic.averageValue)}',
    minText: '${type.format(summary.minValue)}/${type.format(diastolic.minValue)}',
    maxText: '${type.format(summary.maxValue)}/${type.format(diastolic.maxValue)}',
    // Each measurement brings both halves, so the systolic count is the number of measurements
    readingsCount: summary.readingsCount,
    outOfRangeCount: summary.outOfRangeCount + diastolic.outOfRangeCount,
    stability: summary.stability.index >= diastolic.stability.index ? summary.stability : diastolic.stability,
  );
}
