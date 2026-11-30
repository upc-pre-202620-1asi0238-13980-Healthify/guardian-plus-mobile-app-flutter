import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

/// What a routine screen reports, so it can say so in the user's language: a confirmation of an action or
/// what the screen was doing when it failed.
enum RoutineNotice {
  // Confirmations
  doseConfirmed,
  doseReviewed,
  doseScheduled,
  appointmentScheduled,
  appointmentCancelled,
  activityAdded,
  activityCompleted,
  medicationRestocked,
  stockRegistered,
  reminderDeleted,
  glassRegistered,
  // Failures
  loadRoutines,
  loadMedication,
  updateDose,
  scheduleDose,
  loadAppointments,
  scheduleAppointment,
  cancelAppointment,
  loadActivity,
  addActivity,
  completeActivity,
  loadHydration,
  saveHydration,
  loadSleep,
  loadInactivity,
  saveInactivity,
  loadStock,
  restockMedication,
  registerStock,
  deleteReminder,
  registerGlass;

  /// [count] and [time] fill the notices that carry them, e.g. the units a new package added.
  String text(AppLocalizations l10n, {int count = 0, String time = ''}) => switch (this) {
    RoutineNotice.doseConfirmed => l10n.routineNoticeDoseConfirmed,
    RoutineNotice.doseReviewed => l10n.routineNoticeDoseReviewed,
    RoutineNotice.doseScheduled => l10n.routineNoticeDoseScheduled(time),
    RoutineNotice.appointmentScheduled => l10n.routineNoticeAppointmentScheduled,
    RoutineNotice.appointmentCancelled => l10n.routineNoticeAppointmentCancelled,
    RoutineNotice.activityAdded => l10n.routineNoticeActivityAdded,
    RoutineNotice.activityCompleted => l10n.routineNoticeActivityCompleted,
    RoutineNotice.medicationRestocked => l10n.routineNoticeMedicationRestocked(count),
    RoutineNotice.stockRegistered => l10n.routineNoticeStockRegistered,
    RoutineNotice.reminderDeleted => l10n.routineNoticeReminderDeleted,
    RoutineNotice.glassRegistered => l10n.routineNoticeGlassRegistered,
    RoutineNotice.loadRoutines => l10n.routineErrorLoadRoutines,
    RoutineNotice.loadMedication => l10n.routineErrorLoadMedication,
    RoutineNotice.updateDose => l10n.routineErrorUpdateDose,
    RoutineNotice.scheduleDose => l10n.routineErrorScheduleDose,
    RoutineNotice.loadAppointments => l10n.routineErrorLoadAppointments,
    RoutineNotice.scheduleAppointment => l10n.routineErrorScheduleAppointment,
    RoutineNotice.cancelAppointment => l10n.routineErrorCancelAppointment,
    RoutineNotice.loadActivity => l10n.routineErrorLoadActivity,
    RoutineNotice.addActivity => l10n.routineErrorAddActivity,
    RoutineNotice.completeActivity => l10n.routineErrorCompleteActivity,
    RoutineNotice.loadHydration => l10n.routineErrorLoadHydration,
    RoutineNotice.saveHydration => l10n.routineErrorSaveHydration,
    RoutineNotice.loadSleep => l10n.routineErrorLoadSleep,
    RoutineNotice.loadInactivity => l10n.routineErrorLoadInactivity,
    RoutineNotice.saveInactivity => l10n.routineErrorSaveInactivity,
    RoutineNotice.loadStock => l10n.routineErrorLoadStock,
    RoutineNotice.restockMedication => l10n.routineErrorRestockMedication,
    RoutineNotice.registerStock => l10n.routineErrorRegisterStock,
    RoutineNotice.deleteReminder => l10n.routineErrorDeleteReminder,
    RoutineNotice.registerGlass => l10n.routineErrorRegisterGlass,
  };
}

/// A message of a routine screen: the platform's own reason when it rejected a request, or the app's text
/// for [notice] for anything else, such as an answer the app cannot read.
class RoutineMessage {
  final RoutineNotice notice;
  final String? platformMessage;
  final int count;
  final String time;

  const new(this.notice, {this.platformMessage, this.count = 0, this.time = ''});

  factory RoutineMessage.failure(Object error, RoutineNotice notice) {
    return RoutineMessage(notice, platformMessage: error is ApiException ? error.message : null);
  }

  String text(AppLocalizations l10n) => platformMessage ?? notice.text(l10n, count: count, time: time);

  @override
  bool operator ==(Object other) =>
      other is RoutineMessage &&
      other.notice == notice &&
      other.platformMessage == platformMessage &&
      other.count == count &&
      other.time == time;

  @override
  int get hashCode => Object.hash(notice, platformMessage, count, time);
}

/// A view model with one-off messages, the app's version of the prototype's toast: a confirmation of an
/// action ("Dosis registrada como administrada") or the platform's own reason for rejecting it.
abstract interface class RoutineMessageSource implements Listenable {
  RoutineMessage? get message;

  void onMessageShown();
}

/// Shows each message of [source] once in a snack bar and tells it the message was shown.
class RoutineMessageEffect extends StatefulWidget {
  final RoutineMessageSource source;
  final Widget child;

  const new({super.key, required this.source, required this.child});

  @override
  State<RoutineMessageEffect> createState() => _RoutineMessageEffectState();
}

class _RoutineMessageEffectState extends State<RoutineMessageEffect> {
  @override
  void initState() {
    super.initState();
    widget.source.addListener(_showMessage);
  }

  @override
  void dispose() {
    widget.source.removeListener(_showMessage);
    super.dispose();
  }

  void _showMessage() {
    final message = widget.source.message;
    if (message == null || !mounted) return;
    widget.source.onMessageShown();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message.text(context.l10n))));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
