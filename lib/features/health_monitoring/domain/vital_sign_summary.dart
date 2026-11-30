import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';

/// STABLE with no reading out of range, RECURRENT past three of them, UNSTABLE in between (platform rule).
/// Declared from calm to alarming, so the index also orders them by concern.
enum StabilityIndex { stable, unstable, recurrent }

/// Average, extremes and stability of one vital sign within a health report.
class VitalSignSummary {
  final VitalSignType type;
  final double averageValue;
  final double minValue;
  final double maxValue;
  final int readingsCount;
  final int outOfRangeCount;
  final StabilityIndex stability;

  const new({
    required this.type,
    required this.averageValue,
    required this.minValue,
    required this.maxValue,
    required this.readingsCount,
    required this.outOfRangeCount,
    required this.stability,
  });
}
