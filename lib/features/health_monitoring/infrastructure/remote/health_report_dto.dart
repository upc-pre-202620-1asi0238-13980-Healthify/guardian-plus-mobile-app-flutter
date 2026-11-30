/// A compiled report as the platform sends it (HealthReportResource).
class HealthReportDto {
  final String id;
  final String careRecipientProfileId;
  final String reportType;
  final String periodStart;
  final String periodEnd;
  final List<VitalSignSummaryDto> summaries;
  final int recurrentAnomaliesCount;
  final bool clinicallyStable;
  final String generatedAt;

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

  factory HealthReportDto.fromJson(Map<String, dynamic> json) {
    final List summaries = json['summaries'] ?? const [];
    return HealthReportDto(
      id: json['id'],
      careRecipientProfileId: json['careRecipientProfileId'],
      reportType: json['reportType'],
      periodStart: json['periodStart'],
      periodEnd: json['periodEnd'],
      summaries: summaries.map((summary) => VitalSignSummaryDto.fromJson(summary)).toList(),
      recurrentAnomaliesCount: (json['recurrentAnomaliesCount'] as num).toInt(),
      clinicallyStable: json['clinicallyStable'],
      generatedAt: json['generatedAt'],
    );
  }
}

class VitalSignSummaryDto {
  final String metricType;
  final double averageValue;
  final double minValue;
  final double maxValue;
  final int readingsCount;
  final int outOfRangeCount;
  final String stabilityIndex;

  const new({
    required this.metricType,
    required this.averageValue,
    required this.minValue,
    required this.maxValue,
    required this.readingsCount,
    required this.outOfRangeCount,
    required this.stabilityIndex,
  });

  factory VitalSignSummaryDto.fromJson(Map<String, dynamic> json) {
    return VitalSignSummaryDto(
      metricType: json['metricType'],
      averageValue: (json['averageValue'] as num).toDouble(),
      minValue: (json['minValue'] as num).toDouble(),
      maxValue: (json['maxValue'] as num).toDouble(),
      readingsCount: (json['readingsCount'] as num).toInt(),
      outOfRangeCount: (json['outOfRangeCount'] as num).toInt(),
      stabilityIndex: json['stabilityIndex'],
    );
  }
}

/// GenerateHealthReportResource of the platform; dates as yyyy-MM-dd.
class GenerateHealthReportRequestDto {
  final String careRecipientProfileId;
  final String generatedByUserId;
  final String periodStart;
  final String periodEnd;

  const new({
    required this.careRecipientProfileId,
    required this.generatedByUserId,
    required this.periodStart,
    required this.periodEnd,
  });

  Map<String, dynamic> toJson() {
    return {
      'careRecipientProfileId': careRecipientProfileId,
      'generatedByUserId': generatedByUserId,
      'periodStart': periodStart,
      'periodEnd': periodEnd,
    };
  }
}
