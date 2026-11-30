import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_summary.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/vital_signs_labels.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/health_report/health_report_labels.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/components/export_record_sheet.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/weekly_report.dart';

/// Opens "Reporte semanal" over the history.
Future<void> showWeeklyReportSheet(
  BuildContext context, {
  required WeeklyReport weeklyReport,
  required String careRecipientName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => WeeklyReportSheet(weeklyReport: weeklyReport, careRecipientName: careRecipientName),
  );
}

/// "Reporte semanal" (US24): how stable the week was, the alerts and medication around it, and each sign's
/// behaviour.
class WeeklyReportSheet extends StatelessWidget {
  final WeeklyReport weeklyReport;
  final String careRecipientName;

  const new({super.key, required this.weeklyReport, required this.careRecipientName});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final report = weeklyReport.report;
    final automatic = report.reportType == HealthReportType.weeklyAutomatic;
    final recurrent = weeklyReport.recurrentParameters;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.paddingOf(context).bottom + 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Reporte semanal', style: text.titleLarge?.copyWith(color: colors.onSurface)),
                      const SizedBox(height: 4),
                      Text(
                        '$careRecipientName · ${report.periodLabel}',
                        style: dataLabelStyle.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                SheetCloseButton(onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 20),
            _Indicators(weeklyReport: weeklyReport),
            const SizedBox(height: 24),
            const SheetSectionLabel('Comportamiento por parámetro'),
            for (final row in weeklyReport.parameters) ...[const SizedBox(height: 12), _ParameterRow(row: row)],
            if (recurrent.isNotEmpty) ...[const SizedBox(height: 20), _RecurrentNotice(rows: recurrent)],
            const SizedBox(height: 24),
            Text(
              '${automatic ? 'Generado automáticamente' : 'Generado a pedido'} el ${report.generatedAtLabel}',
              textAlign: TextAlign.center,
              style: dataLabelStyle.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            Text(
              automatic ? 'US24 · Síntesis semanal automatizada' : 'US24 · Síntesis semanal a pedido',
              textAlign: TextAlign.center,
              style: dataLabelStyle.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _Indicators extends StatelessWidget {
  final WeeklyReport weeklyReport;

  const new({required this.weeklyReport});

  @override
  Widget build(BuildContext context) {
    final adherence = weeklyReport.medicationAdherence;
    final noDosesDue = adherence != null && !adherence.hasDueReminders;
    final divider = VerticalDivider(width: 1, color: GuardianColors.border);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: GuardianColors.border),
        borderRadius: BorderRadius.circular(GuardianRadius.large),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _Indicator(
                label: 'Estabilidad',
                value: weeklyReport.stabilityPercentage?.toString(),
                suffix: '%',
                caption: 'signos vitales',
              ),
            ),
            divider,
            Expanded(
              child: _Indicator(
                label: 'Alertas',
                value: weeklyReport.alertsTriggered?.toString(),
                caption: 'disparadas',
              ),
            ),
            divider,
            // With no dose scheduled in the week there is no adherence to speak of, so it reads "--"
            Expanded(
              child: _Indicator(
                label: 'Adherencia',
                value: noDosesDue ? null : adherence?.percentage.toString(),
                suffix: '%',
                caption: noDosesDue ? 'sin tomas programadas' : 'medicación',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  final String label;
  final String? value;
  final String? suffix;
  final String caption;

  const new({required this.label, required this.value, this.suffix, required this.caption});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: text.labelSmall?.copyWith(letterSpacing: 1, color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              text: value ?? '--',
              style: dataLabelStyle.copyWith(fontSize: 28, height: 32 / 28, color: colors.onSurface),
              children: [
                if (value != null && suffix != null)
                  TextSpan(text: suffix, style: dataLabelStyle.copyWith(color: colors.onSurface)),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ParameterRow extends StatelessWidget {
  final SummaryRow row;

  const new({required this.row});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final recurrent = row.stability == StabilityIndex.recurrent;
    final anomalies = switch (row.outOfRangeCount) {
      0 => 'Sin anomalías esta semana',
      1 => '1 anomalía esta semana',
      final count => '$count anomalías esta semana',
    };
    // "Recurrente" is the one alarm of the sheet, so it is the only solid chip
    final (chipColor, chipText, chipLabel) = switch (row.stability) {
      StabilityIndex.stable => (GuardianColors.accentMint, GuardianColors.accentForeground, 'Estable'),
      StabilityIndex.unstable => (GuardianColors.noticeContainer, GuardianColors.onNoticeContainer, 'En observación'),
      StabilityIndex.recurrent => (GuardianColors.destructive, GuardianColors.destructiveForeground, 'Recurrente'),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: recurrent ? GuardianColors.destructivePastel : colors.surface,
        border: Border.all(
          color: recurrent ? GuardianColors.destructive.withValues(alpha: 0.35) : GuardianColors.border,
        ),
        borderRadius: BorderRadius.circular(GuardianRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.type.title, style: text.titleSmall?.copyWith(fontSize: 16, color: colors.onSurface)),
                  const SizedBox(height: 2),
                  Text(anomalies, style: dataLabelStyle.copyWith(color: colors.onSurfaceVariant)),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(color: chipColor, borderRadius: BorderRadius.circular(GuardianRadius.large)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(chipLabel, style: text.labelMedium?.copyWith(color: chipText)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecurrentNotice extends StatelessWidget {
  final List<SummaryRow> rows;

  const new({required this.rows});

  // Who should look at a sign that keeps leaving its range
  static String _specialtyOf(VitalSignType type) => switch (type) {
    VitalSignType.hr || VitalSignType.bpSys || VitalSignType.bpDia => 'cardiología',
    VitalSignType.spo2 || VitalSignType.respRate => 'neumología',
    VitalSignType.temp => 'medicina general',
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final sentences = [
      for (final row in rows)
        '${row.type.title} superó el umbral en ${row.outOfRangeCount} '
            '${row.outOfRangeCount == 1 ? 'ocasión' : 'ocasiones'}.',
    ];
    final specialties = rows.map((row) => _specialtyOf(row.type)).toSet().toList();
    // "cardiología, neumología y medicina general"
    final specialtyList = specialties.length == 1
        ? specialties.single
        : '${specialties.sublist(0, specialties.length - 1).join(', ')} y ${specialties.last}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: GuardianColors.destructivePastel,
        border: Border.all(color: GuardianColors.destructive.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(GuardianRadius.large),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('!', style: text.titleMedium?.copyWith(color: GuardianColors.destructive)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rows.length == 1 ? 'Parámetro recurrente detectado' : 'Parámetros recurrentes detectados',
                    style: text.titleSmall?.copyWith(fontSize: 16, color: GuardianColors.destructive),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${sentences.join(' ')} Se recomienda revisión médica preventiva con $specialtyList.',
                    style: text.bodyMedium?.copyWith(color: GuardianColors.destructive.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
