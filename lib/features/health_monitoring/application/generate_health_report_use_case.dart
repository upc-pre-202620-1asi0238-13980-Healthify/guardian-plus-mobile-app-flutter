import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report_repository.dart';

class GenerateHealthReportUseCase {
  final HealthReportRepository repository;

  const new({required this.repository});

  Future<HealthReport> execute({
    required String careRecipientProfileId,
    required String generatedByUserId,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) {
    return repository.generateHealthReport(
      careRecipientProfileId: careRecipientProfileId,
      generatedByUserId: generatedByUserId,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
  }
}
