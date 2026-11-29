import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/activity_status.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_type.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/sleep_classification.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_labels.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_tone.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routines_state.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';

/// The seven routines of the "Todas las rutinas" list, in the order of the prototype.
enum RoutineCategory {
  medication(Icons.medication_outlined, RoutineTone.mint),
  appointments(Icons.calendar_today_outlined, RoutineTone.blue),
  activity(Icons.directions_walk, RoutineTone.mint),
  hydration(Icons.water_drop_outlined, RoutineTone.blue),
  sleep(Icons.bedtime_outlined, RoutineTone.violet),
  inactivity(Icons.warning_amber_rounded, RoutineTone.orange),
  stock(Icons.layers_outlined, RoutineTone.yellow);

  final IconData icon;
  final RoutineTone tone;

  const RoutineCategory(this.icon, this.tone);

  String title(AppLocalizations l10n) => switch (this) {
    RoutineCategory.medication => l10n.routineMedicationTitle,
    RoutineCategory.appointments => l10n.routineAppointmentsTitle,
    RoutineCategory.activity => l10n.routineActivityTitle,
    RoutineCategory.hydration => l10n.routineHydrationTitle,
    RoutineCategory.sleep => l10n.routineSleepTitle,
    RoutineCategory.inactivity => l10n.routineInactivityTitle,
    RoutineCategory.stock => l10n.routineStockTitle,
  };

  /// The routine screen a reminder of [type] belongs to, e.g. for the "Siguiente" card.
  static RoutineCategory of(ReminderType type) {
    return switch (type) {
      ReminderType.medication => medication,
      ReminderType.appointment => appointments,
      ReminderType.physicalActivity => activity,
      ReminderType.hydration => hydration,
    };
  }
}

/// Second line of a category card and its optional badge ("1 pendiente", "Fragmentado", "Reponer"…).
class RoutineCategorySummary {
  final String detail;
  final String? badge;
  final RoutineTone badgeTone;

  const new({required this.detail, this.badge, this.badgeTone = RoutineTone.mint});
}

extension RoutineCategorySummaries on RoutinesState {
  RoutineCategorySummary summaryOf(AppLocalizations l10n, RoutineCategory category) {
    return switch (category) {
      RoutineCategory.medication => _medicationSummary(l10n),
      RoutineCategory.appointments => _appointmentsSummary(l10n),
      RoutineCategory.activity => _activitySummary(l10n),
      RoutineCategory.hydration => _hydrationSummary(l10n),
      RoutineCategory.sleep => _sleepSummary(l10n),
      RoutineCategory.inactivity => _inactivitySummary(l10n),
      RoutineCategory.stock => _stockSummary(l10n),
    };
  }

  RoutineCategorySummary _medicationSummary(AppLocalizations l10n) {
    final count = countOf(ReminderType.medication);
    if (count.total == 0) return RoutineCategorySummary(detail: l10n.routinesMedicationNone);
    return RoutineCategorySummary(
      detail: l10n.routinesMedicationDoses(count.total),
      badge: count.pending > 0 ? l10n.routinesPendingCount(count.pending) : null,
      badgeTone: RoutineTone.yellow,
    );
  }

  RoutineCategorySummary _appointmentsSummary(AppLocalizations l10n) {
    final appointment = nextAppointment;
    if (appointment == null) return RoutineCategorySummary(detail: l10n.routinesAppointmentsNone);
    return RoutineCategorySummary(
      detail: l10n.routinesAppointmentsNext(
        dayLabel(l10n, appointment.scheduledTime, now),
        formatClockTime(appointment.scheduledTime),
      ),
    );
  }

  RoutineCategorySummary _activitySummary(AppLocalizations l10n) {
    final count = countOf(ReminderType.physicalActivity);
    if (count.total == 0) return RoutineCategorySummary(detail: l10n.routineActivityNoneToday);
    return RoutineCategorySummary(
      detail: l10n.routineActivityCompletedOfTotal(count.completed, count.total),
      badge: '${count.percentage}%',
    );
  }

  RoutineCategorySummary _hydrationSummary(AppLocalizations l10n) {
    final plan = hydrationPlan;
    if (plan == null) return RoutineCategorySummary(detail: l10n.routinesHydrationNotConfigured);
    return RoutineCategorySummary(
      detail: hydrationIntervalLabel(l10n, plan.intervalHours),
      badge: plan.active ? l10n.routinesHydrationActive : l10n.routinesHydrationPaused,
      badgeTone: plan.active ? RoutineTone.mint : RoutineTone.muted,
    );
  }

  RoutineCategorySummary _sleepSummary(AppLocalizations l10n) {
    final sleep = lastSleep;
    if (sleep == null) return RoutineCategorySummary(detail: l10n.routinesSleepNone);
    final duration = formatSleepDuration(sleep.durationMinutes);
    final fragmented = sleep.classification == SleepClassification.fragmented;
    return RoutineCategorySummary(
      detail: isSameDay(sleep.endTime, now)
          ? l10n.routinesSleepLastNight(duration)
          : l10n.routinesSleepOnDate(duration, formatDayAndMonth(l10n, sleep.endTime)),
      badge: fragmented ? l10n.routineSleepFragmented : l10n.routineSleepRegular,
      badgeTone: fragmented ? RoutineTone.orange : RoutineTone.mint,
    );
  }

  RoutineCategorySummary _inactivitySummary(AppLocalizations l10n) {
    final monitor = activityMonitor;
    if (monitor == null) return RoutineCategorySummary(detail: l10n.routineInactivityNoData);
    final inactiveSince = monitor.inactivitySince;
    // The only case worth a badge: the person has not moved for longer than the threshold
    if (monitor.status == ActivityStatus.inactivityDetected && inactiveSince != null) {
      return RoutineCategorySummary(
        detail: l10n.routinesInactivitySince(formatClockTime(inactiveSince)),
        badge: l10n.routineInactivityTitle,
        badgeTone: RoutineTone.orange,
      );
    }
    return RoutineCategorySummary(
      detail: monitor.detectionEnabled ? l10n.routinesInactivityWatchOn : l10n.routinesInactivityWatchOff,
    );
  }

  RoutineCategorySummary _stockSummary(AppLocalizations l10n) {
    final stock = lowestStock;
    if (stock == null) return RoutineCategorySummary(detail: l10n.routineStockNone);
    return RoutineCategorySummary(
      detail: l10n.routinesStockDays(stock.medicationName, stock.wholeDaysOfSupply),
      badge: medicationStocks.any((stock) => stock.restockRecommended) ? l10n.routinesStockRestock : null,
      badgeTone: RoutineTone.orange,
    );
  }
}
