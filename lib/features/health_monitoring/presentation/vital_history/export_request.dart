import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';

/// Days a record is exported for, both ends included, at midnight.
class ExportRange {
  final DateTime start;
  final DateTime end;

  const new({required this.start, required this.end});

  // Compared by value, so a range the platform found empty is recognised when it is picked again
  @override
  bool operator ==(Object other) => other is ExportRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// A report compiled for "Exportar expediente", and the signs the person chose to include in the PDF.
class ExportRequest {
  final HealthReport report;
  final Set<VitalSignType> metrics;

  const new({required this.report, required this.metrics});
}
