import 'package:guardian_plus_app/features/care_routines_wellness/domain/adherence.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_summary.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/health_report/health_report_labels.dart';

/// What "Reporte semanal" shows: the platform's report of the week, plus the alerts and the medication of the
/// same days, which belong to other contexts. Either of those may be missing if its request failed.
class WeeklyReport {
  final HealthReport report;
  final int? alertsTriggered;
  final Adherence? medicationAdherence;

  const new({required this.report, this.alertsTriggered, this.medicationAdherence});

  /// Share of the week's readings that stayed within their normal range, every sign together.
  int? get stabilityPercentage {
    final total = report.readingsCount;
    if (total == 0) return null;
    return ((total - report.outOfRangeCount) * 100 / total).round();
  }

  // Most worrying first: recurrent, then unstable, then stable; more anomalies first within each
  List<SummaryRow> get parameters => report.summaryRows
    ..sort((a, b) {
      final byStability = b.stability.index.compareTo(a.stability.index);
      return byStability != 0 ? byStability : b.outOfRangeCount.compareTo(a.outOfRangeCount);
    });

  List<SummaryRow> get recurrentParameters =>
      parameters.where((row) => row.stability == StabilityIndex.recurrent).toList();
}
