import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_summary.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';

enum HealthReportType { onDemand, weeklyAutomatic }

/// Summary of every vital sign over a period, compiled by the platform on demand or every week.
class HealthReport {
  final String id;
  final String careRecipientProfileId;
  final HealthReportType reportType;
  // Calendar days, both included, at midnight
  final DateTime periodStart;
  final DateTime periodEnd;
  final List<VitalSignSummary> summaries;
  final int recurrentAnomaliesCount;
  // Every sign stayed within its normal range for the whole period
  final bool clinicallyStable;
  final DateTime generatedAt;

  const new({
    required this.id,
    required this.careRecipientProfileId,
    required this.reportType,
    required this.periodStart,
    required this.periodEnd,
    required this.summaries,
    required this.recurrentAnomaliesCount,
    required this.clinicallyStable,
    required this.generatedAt,
  });

  int get readingsCount => summaries.fold(0, (total, summary) => total + summary.readingsCount);

  int get outOfRangeCount => summaries.fold(0, (total, summary) => total + summary.outOfRangeCount);

  VitalSignSummary? operator [](VitalSignType type) => summaries.where((summary) => summary.type == type).firstOrNull;
}
