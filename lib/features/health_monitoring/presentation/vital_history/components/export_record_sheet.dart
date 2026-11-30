import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/vital_filter.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/vital_signs_labels.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/health_report/health_report_labels.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/export_request.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/vital_history_state.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/vital_history_view_model.dart';

/// Opens "Exportar expediente"; the compiled report and the chosen signs, or null if the sheet was closed.
Future<ExportRequest?> showExportRecordSheet(BuildContext context, {required VitalHistoryViewModel viewModel}) {
  return showModalBottomSheet<ExportRequest>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    builder: (context) => ExportRecordSheet(viewModel: viewModel),
  );
}

enum _ExportPeriod { last30Days, last7Days, custom }

/// "Exportar expediente": the days and the signs that go into the PDF of the person's record.
class ExportRecordSheet extends StatefulWidget {
  final VitalHistoryViewModel viewModel;

  const new({super.key, required this.viewModel});

  @override
  State<ExportRecordSheet> createState() => _ExportRecordSheetState();
}

class _ExportRecordSheetState extends State<ExportRecordSheet> {
  // What is being picked is purely visual until "Generar", so it lives here and not in the view model
  _ExportPeriod _period = _ExportPeriod.last30Days;
  ExportRange? _custom;
  final Set<VitalSignType> _metrics = {...displayedVitalTypes};

  ExportRange? _rangeOf(_ExportPeriod period, DateTime today) => switch (period) {
    _ExportPeriod.last30Days => ExportRange(start: DateTime(today.year, today.month, today.day - 29), end: today),
    _ExportPeriod.last7Days => ExportRange(start: DateTime(today.year, today.month, today.day - 6), end: today),
    _ExportPeriod.custom => _custom,
  };

  Future<void> _pickCustomRange(DateTime today) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 2),
      // The record has no future to export
      lastDate: today,
      initialDateRange: _custom == null ? null : DateTimeRange(start: _custom!.start, end: _custom!.end),
      saveText: 'Listo',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _custom = ExportRange(start: DateUtils.dateOnly(picked.start), end: DateUtils.dateOnly(picked.end));
      _period = _ExportPeriod.custom;
    });
  }

  Future<void> _export(ExportRange range) async {
    final request = await widget.viewModel.exportRecord(range, {..._metrics});
    if (request != null && mounted) Navigator.pop(context, request);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, child) {
        final state = widget.viewModel.state;
        final today = state.today;
        final selectedRange = _rangeOf(_period, today);
        final isExporting = state.busyAction == ReportAction.exportPdf;

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.paddingOf(context).bottom + 20),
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
                          Text('Exportar expediente', style: text.titleLarge?.copyWith(color: colors.onSurface)),
                          Text(
                            '${widget.viewModel.careRecipientName} · Signos vitales',
                            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    SheetCloseButton(onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 28),
                const SheetSectionLabel('Período de tiempo'),
                const SizedBox(height: 14),
                for (final (period, title) in [
                  (_ExportPeriod.last30Days, 'Últimos 30 días'),
                  (_ExportPeriod.last7Days, 'Últimos 7 días'),
                  (_ExportPeriod.custom, 'Personalizado'),
                ]) ...[
                  _PeriodOption(
                    title: title,
                    range: _rangeOf(period, today),
                    isEmpty: state.emptyRanges.contains(_rangeOf(period, today)),
                    selected: _period == period,
                    // Picking "Personalizado" always asks for the dates, so a previous range can be changed
                    onTap: period == _ExportPeriod.custom
                        ? () => _pickCustomRange(today)
                        : () => setState(() => _period = period),
                  ),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 14),
                const SheetSectionLabel('Métricas incluidas'),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in displayedVitalTypes)
                      FilterChip(
                        label: Text(type.title),
                        selected: _metrics.contains(type),
                        showCheckmark: false,
                        onSelected: (selected) => setState(() => selected ? _metrics.add(type) : _metrics.remove(type)),
                      ),
                  ],
                ),
                if (state.actionMessage case final message? when !isExporting) ...[
                  const SizedBox(height: 16),
                  Text(message, style: text.bodyMedium?.copyWith(color: colors.error)),
                ],
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: selectedRange != null && _metrics.isNotEmpty && !isExporting
                      ? () => _export(selectedRange)
                      : null,
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), shape: const StadiumBorder()),
                  icon: isExporting
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: colors.onPrimary),
                        )
                      : const Icon(Icons.download, size: 18),
                  label: Text(isExporting ? 'Preparando el PDF…' : 'Generar y exportar PDF'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PeriodOption extends StatelessWidget {
  final String title;
  final ExportRange? range;
  final bool isEmpty;
  final bool selected;
  final VoidCallback onTap;

  const new({
    required this.title,
    required this.range,
    required this.isEmpty,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final subtitle = switch (range) {
      null => 'Elige las fechas',
      final range when isEmpty => '${periodText(range.start, range.end)} · sin datos',
      final range => periodText(range.start, range.end),
    };

    return Material(
      color: selected ? GuardianColors.accentMint.withValues(alpha: 0.6) : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GuardianRadius.large),
        side: BorderSide(color: selected ? colors.primary : GuardianColors.border, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GuardianRadius.large),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              _SelectionBox(selected: selected),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.bodyLarge?.copyWith(fontSize: 17, color: colors.onSurface)),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      // The whole line turns orange, as in the prototype, so the empty range is noticed
                      style: dataLabelStyle.copyWith(
                        color: isEmpty ? GuardianColors.pastelOrangeText : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Rounded square with a dot, the prototype's single-choice mark
class _SelectionBox extends StatelessWidget {
  final bool selected;

  const new({required this.selected});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? colors.primary : colors.surface,
        borderRadius: BorderRadius.circular(GuardianRadius.subtle),
        border: Border.all(color: selected ? colors.primary : GuardianColors.border, width: 1.5),
      ),
      child: selected
          ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: colors.onPrimary, shape: BoxShape.circle),
            )
          : null,
    );
  }
}

/// Rounded square "×" of the prototype's sheets.
class SheetCloseButton extends StatelessWidget {
  final VoidCallback onPressed;

  const new({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onPressed,
      tooltip: 'Cerrar',
      icon: const Icon(Icons.close),
      style: IconButton.styleFrom(
        backgroundColor: GuardianColors.neutralMuted,
        minimumSize: const Size.square(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GuardianRadius.medium)),
      ),
    );
  }
}

/// "PERÍODO DE TIEMPO", "COMPORTAMIENTO POR PARÁMETRO"…: the spaced capitals that open each block of a sheet.
class SheetSectionLabel extends StatelessWidget {
  final String text;

  const new(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(letterSpacing: 1.2, color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}
