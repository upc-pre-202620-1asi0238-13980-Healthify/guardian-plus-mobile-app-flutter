import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/features/health_monitoring/infrastructure/remote/health_report_dto.dart';

class HealthReportApi {
  final ApiClient client;

  const new({required this.client});

  Future<HealthReportDto> generateHealthReport(GenerateHealthReportRequestDto request) async {
    final json = await client.post('health-reports', body: request.toJson());
    return HealthReportDto.fromJson(json);
  }

  Future<List<HealthReportDto>> getHealthReports(String careRecipientProfileId) async {
    final List jsons = await client.get('health-reports/care-recipient/$careRecipientProfileId');
    return jsons.map((json) => HealthReportDto.fromJson(json)).toList();
  }
}
