import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/get_adherence_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/adherence.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_type.dart';
import 'package:guardian_plus_app/features/emergency_alerting/application/get_alert_history_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/generate_health_report_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/get_health_reports_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/get_live_vital_signs_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/application/get_vital_sign_history_use_case.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/health_report.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/no_readings_in_period_exception.dart';
import 'package:guardian_plus_app/features/health_monitoring/domain/vital_sign_type.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/vital_filter.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/export_request.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/vital_history_state.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/weekly_report.dart';

/// "Salud › Historial": the readings of the chosen period and the normal ranges to judge them.
class VitalHistoryViewModel extends ChangeNotifier {
  final GetVitalSignHistoryUseCase getVitalSignHistory;
  final GetLiveVitalSignsUseCase getLiveVitalSigns;
  final GenerateHealthReportUseCase generateHealthReport;
  final GetHealthReportsUseCase getHealthReports;
  final GetAlertHistoryUseCase getAlertHistory;
  final GetAdherenceUseCase getAdherence;
  final CareContextStore careContextStore;

  // Not loaded here: the Health page loads it when "Historial" opens, so a week of readings is not downloaded
  // at start-up behind a tab nobody is looking at
  new({
    required this.getVitalSignHistory,
    required this.getLiveVitalSigns,
    required this.generateHealthReport,
    required this.getHealthReports,
    required this.getAlertHistory,
    required this.getAdherence,
    required this.careContextStore,
  });

  // Whose data this screen shows: the signed-in account and the person under its care
  late final CareContext _careContext = careContextStore.require();

  VitalHistoryState _state = VitalHistoryState(today: DateUtils.dateOnly(DateTime.now()));
  VitalHistoryState get state => _state;

  // A newer period replaces a load still running, so an older answer cannot land on top of it
  int _loadId = 0;
  bool _disposed = false;

  Future<void> load() async {
    final loadId = ++_loadId;
    final period = _state.filter.period;
    final today = DateUtils.dateOnly(DateTime.now());
    final careRecipientId = _careContext.careRecipientProfileId;
    _emit(_state.copyWith(isLoading: true, errorMessage: () => null));

    // Asked alongside the readings instead of before them
    final rangesRequest = _normalRanges(careRecipientId);

    try {
      // The platform filters by UTC date while the period is drawn on Lima's calendar (UTC−5), so one extra
      // day is asked on each side and the state keeps only the readings that fall inside the local period
      final readings = await getVitalSignHistory.execute(
        careRecipientId,
        from: DateTime(today.year, today.month, today.day - period.dayCount),
        to: DateTime(today.year, today.month, today.day + 1),
      );
      final ranges = await rangesRequest;
      if (loadId != _loadId) return;
      _emit(_state.copyWith(isLoading: false, readings: readings, ranges: ranges, period: period, today: today));
    } catch (e) {
      if (loadId != _loadId) return;
      _emit(_state.copyWith(
        isLoading: false,
        errorMessage: () => e is ApiException ? e.message : 'No se pudo cargar el historial',
      ));
    }
  }

  // Ranges only colour the badges; without them the history still makes sense
  Future<Map<VitalSignType, NormalRange>> _normalRanges(String careRecipientId) async {
    try {
      final live = await getLiveVitalSigns.execute(careRecipientId);
      return {for (final sign in live.vitalSigns) sign.type: (min: sign.normalMinimum, max: sign.normalMaximum)};
    } catch (_) {
      return const {};
    }
  }

  // Every type of the period is already loaded, so switching is local
  void selectType(VitalSignType type) {
    _emit(_state.copyWith(selectedType: type));
  }

  String get careRecipientName => _careContext.careRecipientName;

  static const _weekDays = 7;

  /// "Reporte semanal": the platform compiles one every Sunday on its own (US24). The latest one is shown if it
  /// covers the last week; otherwise the last seven days are compiled now. The sheet adds the alerts triggered
  /// and the medication adherence of the same days. Null when no report could be had.
  Future<WeeklyReport?> openWeeklyReport() async {
    if (_state.busyAction != null) return null;
    final today = _state.today;
    final careRecipientId = _careContext.careRecipientProfileId;
    _emit(_state.copyWith(busyAction: () => ReportAction.weeklyReport, actionMessage: () => null));
    try {
      final weekAgo = DateTime(today.year, today.month, today.day - _weekDays);
      HealthReport? report;
      try {
        report = (await getHealthReports.execute(careRecipientId))
            .where((report) =>
                report.reportType == HealthReportType.weeklyAutomatic && !report.periodEnd.isBefore(weekAgo))
            .firstOrNull;
      } catch (_) {
        // Without the list, the week is compiled now
      }
      report ??= await generateHealthReport.execute(
        careRecipientProfileId: careRecipientId,
        generatedByUserId: _careContext.userAccountId,
        periodStart: DateTime(today.year, today.month, today.day - (_weekDays - 1)),
        periodEnd: today,
      );

      // Both are extras of the sheet, so they are asked together and a failure only blanks its own box
      final (alerts, adherence) = await (_alertsDuring(report), _medicationAdherenceDuring(report)).wait;
      _emit(_state.copyWith(busyAction: () => null));
      return WeeklyReport(report: report, alertsTriggered: alerts, medicationAdherence: adherence);
    } catch (e) {
      _emit(_state.copyWith(busyAction: () => null, actionMessage: () => _messageOf(e)));
      return null;
    }
  }

  Future<int?> _alertsDuring(HealthReport report) async {
    try {
      final end = report.periodEnd;
      final page = await getAlertHistory.execute(
        careRecipientProfileId: report.careRecipientProfileId,
        from: report.periodStart,
        to: DateTime(end.year, end.month, end.day + 1),
        size: 1,
      );
      return page.totalElements;
    } catch (_) {
      return null;
    }
  }

  Future<Adherence?> _medicationAdherenceDuring(HealthReport report) async {
    try {
      return await getAdherence.execute(
        personUnderCareId: report.careRecipientProfileId,
        type: ReminderType.medication,
        from: report.periodStart,
        to: report.periodEnd,
      );
    } catch (_) {
      return null;
    }
  }

  /// "Generar y exportar PDF": the platform compiles the range, then the page draws the chosen signs. Null when
  /// it could not be compiled; an empty range is remembered so the sheet marks it "sin datos".
  Future<ExportRequest?> exportRecord(ExportRange range, Set<VitalSignType> metrics) async {
    if (_state.busyAction != null || metrics.isEmpty) return null;
    _emit(_state.copyWith(busyAction: () => ReportAction.exportPdf, actionMessage: () => null));
    try {
      final report = await generateHealthReport.execute(
        careRecipientProfileId: _careContext.careRecipientProfileId,
        generatedByUserId: _careContext.userAccountId,
        periodStart: range.start,
        periodEnd: range.end,
      );
      _emit(_state.copyWith(busyAction: () => null));
      return ExportRequest(report: report, metrics: metrics);
    } catch (e) {
      _emit(_state.copyWith(
        busyAction: () => null,
        emptyRanges: e is NoReadingsInPeriodException ? {..._state.emptyRanges, range} : null,
        actionMessage: () => _messageOf(e),
      ));
      return null;
    }
  }

  static String _messageOf(Object error) => switch (error) {
    NoReadingsInPeriodException(:final message) || ApiException(:final message) => message,
    _ => 'No se pudo generar el reporte',
  };

  // Every type of the period is already loaded, so only a new period goes back to the platform
  void applyFilter(VitalFilter filter) {
    final previous = _state.filter;
    _emit(_state.copyWith(filter: filter));
    if (filter.period != previous.period) load();
  }

  void _emit(VitalHistoryState state) {
    // A request can finish after the user has left the screen
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
