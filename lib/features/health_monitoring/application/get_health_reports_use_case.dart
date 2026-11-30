import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report_repository.dart';

class GetHealthReportsUseCase {
  final HealthReportRepository repository;

  const new({required this.repository});

  Future<List<HealthReport>> execute(String careRecipientProfileId) {
    return repository.getHealthReports(careRecipientProfileId);
  }
}
