import 'dart:math';

import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/local_time.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_type.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

// Domain values and dates → interface labels in the user's language. Dates follow the locale of [l10n], so
// "24 abr" in Spanish is "24 Apr" in English.

const _minutesPerDay = 1440;

String _twoDigits(int value) => value.toString().padLeft(2, '0');

extension ReminderTypeLabels on ReminderType {
  IconData get icon {
    return switch (this) {
      ReminderType.medication => Icons.medication_outlined,
      ReminderType.appointment => Icons.calendar_today_outlined,
      ReminderType.physicalActivity => Icons.directions_walk,
      ReminderType.hydration => Icons.water_drop_outlined,
    };
  }

  /// The routine a reminder of this type belongs to, e.g. "Medicación".
  String routineName(AppLocalizations l10n) {
    return switch (this) {
      ReminderType.medication => l10n.routineMedicationTitle,
      ReminderType.appointment => l10n.routineAppointmentsTitle,
      ReminderType.physicalActivity => l10n.routineActivityTitle,
      ReminderType.hydration => l10n.routineHydrationTitle,
    };
  }
}

extension ReminderLabels on Reminder {
  /// The reminder's own title, or the routine it belongs to when the family did not name it.
  String displayTitle(AppLocalizations l10n) {
    final title = this.title;
    return title == null || title.trim().isEmpty ? type.routineName(l10n) : title;
  }

  /// "1 tableta · Después del almuerzo", "Clínica San Gabriel" or "10 minutos", depending on the routine.
  String detailLine(AppLocalizations l10n) {
    final minutes = durationMinutes;
    final duration = minutes != null ? l10n.routineMinutes(minutes) : null;
    return [dosage, instructions, location, duration].nonNulls.where((part) => part.trim().isNotEmpty).join(' · ');
  }
}

/// "14:00" on the phone's time zone.
String formatClockTime(DateTime at) {
  final local = at.toLocal();
  return '${_twoDigits(local.hour)}:${_twoDigits(local.minute)}';
}

/// "22:00" for a time of day.
String formatTimeOfDay(LocalTime time) => '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';

/// "EN 25 MIN", "EN 2 H", "EN 1 H 20 MIN", or "AHORA" once the time has come.
String timeUntil(AppLocalizations l10n, DateTime at, DateTime now) {
  final minutes = at.difference(now).inMinutes;
  if (minutes <= 0) return l10n.routineTimeUntilNow;
  if (minutes < 60) return l10n.routineTimeUntilMinutes(minutes);
  if (minutes % 60 == 0) return l10n.routineTimeUntilHours(minutes ~/ 60);
  return l10n.routineTimeUntilHoursMinutes(minutes ~/ 60, minutes % 60);
}

bool isSameDay(DateTime a, DateTime b) {
  final first = a.toLocal();
  final second = b.toLocal();
  return first.year == second.year && first.month == second.month && first.day == second.day;
}

/// "hoy", "mañana" or "24 abr" on the phone's time zone.
String dayLabel(AppLocalizations l10n, DateTime at, DateTime now) {
  final today = now.toLocal();
  if (isSameDay(at, today)) return l10n.routineToday;
  if (isSameDay(at, DateTime(today.year, today.month, today.day + 1))) return l10n.routineTomorrow;
  return formatDayAndMonth(l10n, at);
}

/// "24 abr" on the phone's time zone.
String formatDayAndMonth(AppLocalizations l10n, DateTime at) {
  final local = at.toLocal();
  return '${local.day} ${_shortMonthName(l10n, local)}';
}

/// "MARTES 23", the date of the "HOY" card.
String formatWeekdayAndDay(AppLocalizations l10n, DateTime at) {
  return DateFormat('EEEE d', l10n.localeName).format(at.toLocal()).toUpperCase();
}

/// "12 de mayo" ("May 12" in English).
String formatDayOfMonth(AppLocalizations l10n, DateTime date) => DateFormat.MMMMd(l10n.localeName).format(date);

/// "12 de mayo de 2026" ("May 12, 2026" in English), the value of a date field.
String formatFullDate(AppLocalizations l10n, DateTime date) => DateFormat.yMMMMd(l10n.localeName).format(date);

/// "ABR", the month of an appointment's date tile.
String formatShortMonth(AppLocalizations l10n, DateTime at) => _shortMonthName(l10n, at.toLocal()).toUpperCase();

/// "Lun", "Mar"… for the rows of a weekly history.
String formatShortWeekday(AppLocalizations l10n, DateTime date) {
  final name = DateFormat.E(l10n.localeName).format(date.toLocal()).replaceAll('.', '');
  return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
}

/// "L", "M", "X"… the single-letter days under the weekly bars; [weekday] goes from DateTime.monday on.
String weekdayInitial(AppLocalizations l10n, int weekday) {
  // 1 January 2024 was a Monday, so its first week gives every weekday in order
  return DateFormat('EEEEE', l10n.localeName).format(DateTime(2024, 1, weekday)).toUpperCase();
}

// "abr" rather than "abr.": the date tiles and short dates of the prototype carry no dot
String _shortMonthName(AppLocalizations l10n, DateTime date) =>
    DateFormat.MMM(l10n.localeName).format(date).replaceAll('.', '');

/// 444 → "7 h 24 min".
String formatSleepDuration(int minutes) => '${minutes ~/ 60} h ${minutes % 60} min';

/// "48 s", "1 min 22 s" (seconds matter while it is short), "18 min" or "1 h 5 min".
String formatDuration(int seconds) {
  if (seconds < 60) return '$seconds s';
  if (seconds < 600 && seconds % 60 != 0) return '${seconds ~/ 60} min ${seconds % 60} s';
  if (seconds < 3600) return '${seconds ~/ 60} min';
  return '${seconds ~/ 3600} h ${(seconds % 3600) ~/ 60} min';
}

/// "25 min" or "1 h 5 min" until [at]; never negative.
String durationUntil(DateTime at, DateTime now) => formatDuration(max(at.difference(now).inSeconds, 60));

/// "Ahora", "Hace 40 s", "Hace 1 min", "Hace 2 h" or "Hace 3 d".
String relativeTime(AppLocalizations l10n, DateTime from, DateTime now) {
  final seconds = max(now.difference(from).inSeconds, 0);
  if (seconds < 5) return l10n.routineTimeNow;
  if (seconds < 60) return l10n.routineTimeSecondsAgo(seconds);
  if (seconds < 3600) return l10n.routineTimeMinutesAgo(seconds ~/ 60);
  if (seconds < 86400) return l10n.routineTimeHoursAgo(seconds ~/ 3600);
  return l10n.routineTimeDaysAgo(seconds ~/ 86400);
}

/// "Aviso 1 hora antes", "Aviso 1 día antes", "Aviso 30 min antes" or "Sin aviso previo".
String leadTimeLabel(AppLocalizations l10n, int minutes) {
  if (minutes <= 0) return l10n.routineLeadTimeNone;
  if (minutes % _minutesPerDay == 0) return l10n.routineLeadTimeDays(minutes ~/ _minutesPerDay);
  if (minutes % 60 == 0) return l10n.routineLeadTimeHours(minutes ~/ 60);
  return l10n.routineLeadTimeMinutes(minutes);
}

/// "Cada hora" or "Cada 2 horas".
String hydrationIntervalLabel(AppLocalizations l10n, int hours) => l10n.routineHydrationEveryHours(hours);

/// "Buen progreso" from 80%, "Regular" from 50%, "Requiere atención" below.
String adherenceLabel(AppLocalizations l10n, int percentage) {
  if (percentage >= 80) return l10n.routineAdherenceGood;
  if (percentage >= 50) return l10n.routineAdherenceFair;
  return l10n.routineAdherenceNeedsAttention;
}
