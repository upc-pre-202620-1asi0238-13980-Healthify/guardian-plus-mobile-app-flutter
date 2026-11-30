import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';

abstract class HealthReportRepository {
  /// Compiles the readings between two calendar days, both included. Throws NoReadingsInPeriodException when
  /// the period has none.
  Future<HealthReport> generateHealthReport({
    required String careRecipientProfileId,
    required String generatedByUserId,
    required DateTime periodStart,
    required DateTime periodEnd,
  });

  /// Newest first.
  Future<List<HealthReport>> getHealthReports(String careRecipientProfileId);
}
