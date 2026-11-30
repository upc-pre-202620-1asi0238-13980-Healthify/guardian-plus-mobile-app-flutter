import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report_repository.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/no_readings_in_period_exception.dart';
import 'package:guardian_plus_app/features/health_monitoring/infrastructure/mappers/health_report_mapper.dart';
import 'package:guardian_plus_app/features/health_monitoring/infrastructure/remote/health_report_api.dart';
import 'package:guardian_plus_app/features/health_monitoring/infrastructure/remote/health_report_dto.dart';

class HealthReportRepositoryImpl implements HealthReportRepository {
  final HealthReportApi api;

  const new({required this.api});

  static const _unprocessable = 422;

  @override
  Future<HealthReport> generateHealthReport({
    required String careRecipientProfileId,
    required String generatedByUserId,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    try {
      final dto = await api.generateHealthReport(GenerateHealthReportRequestDto(
        careRecipientProfileId: careRecipientProfileId,
        generatedByUserId: generatedByUserId,
        periodStart: _isoDate(periodStart),
        periodEnd: _isoDate(periodEnd),
      ));
      return dto.toDomain();
    } on ApiException catch (e) {
      // 422 is the platform's "no readings in the selected period", which the screens show as "sin datos"
      if (e.statusCode == _unprocessable) throw NoReadingsInPeriodException(e.message);
      rethrow;
    }
  }

  // Newest first, the order a caregiver looks for them in
  @override
  Future<List<HealthReport>> getHealthReports(String careRecipientProfileId) async {
    final dtos = await api.getHealthReports(careRecipientProfileId);
    return dtos.map((dto) => dto.toDomain()).toList()..sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
  }

  // The platform reads plain dates (ISO, yyyy-MM-dd)
  static String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
