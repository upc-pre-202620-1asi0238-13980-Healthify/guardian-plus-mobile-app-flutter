import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_summary.dart';
import 'package:guardian_plus_app/features/health_monitoring/infrastructure/mappers/vital_sign_enums_mapper.dart';
import 'package:guardian_plus_app/features/health_monitoring/infrastructure/remote/health_report_dto.dart';

extension HealthReportDtoMapper on HealthReportDto {
  HealthReport toDomain() {
    return HealthReport(
      id: id,
      careRecipientProfileId: careRecipientProfileId,
      reportType: HealthReportTypeMapper.fromApi(reportType),
      periodStart: DateTime.parse(periodStart),
      periodEnd: DateTime.parse(periodEnd),
      // A sign the app does not know yet is left out rather than failing the whole report
      summaries: summaries.map((summary) => summary.toDomainOrNull()).nonNulls.toList(),
      recurrentAnomaliesCount: recurrentAnomaliesCount,
      clinicallyStable: clinicallyStable,
      generatedAt: DateTime.parse(generatedAt).toLocal(),
    );
  }
}

extension VitalSignSummaryDtoMapper on VitalSignSummaryDto {
  VitalSignSummary? toDomainOrNull() {
    final type = VitalSignTypeMapper.tryFromApi(metricType);
    if (type == null) return null;
    return VitalSignSummary(
      type: type,
      averageValue: averageValue,
      minValue: minValue,
      maxValue: maxValue,
      readingsCount: readingsCount,
      outOfRangeCount: outOfRangeCount,
      stability: StabilityIndexMapper.fromApi(stabilityIndex),
    );
  }
}

extension HealthReportTypeMapper on HealthReportType {
  String toApi() {
    return switch (this) {
      HealthReportType.onDemand => 'ON_DEMAND',
      HealthReportType.weeklyAutomatic => 'WEEKLY_AUTOMATIC',
    };
  }

  static HealthReportType fromApi(String value) {
    return HealthReportType.values.firstWhere(
      (type) => type.toApi() == value,
      orElse: () => throw FormatException('Unknown health report type: $value'),
    );
  }
}

extension StabilityIndexMapper on StabilityIndex {
  String toApi() {
    return switch (this) {
      StabilityIndex.stable => 'STABLE',
      StabilityIndex.unstable => 'UNSTABLE',
      StabilityIndex.recurrent => 'RECURRENT',
    };
  }

  static StabilityIndex fromApi(String value) {
    return StabilityIndex.values.firstWhere(
      (stability) => stability.toApi() == value,
      orElse: () => throw FormatException('Unknown stability index: $value'),
    );
  }
}
