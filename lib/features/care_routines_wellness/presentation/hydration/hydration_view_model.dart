import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/configure_hydration_plan_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/confirm_reminder_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/get_hydration_plan_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/get_reminders_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_type.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_day.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_screen_states.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/hydration/hydration_state.dart';

/// "Hidratación": today's glasses against the goal and the plan of periodic reminders.
class HydrationViewModel extends ChangeNotifier implements RoutineMessageSource {
  final GetHydrationPlanUseCase getHydrationPlan;
  final ConfigureHydrationPlanUseCase configureHydrationPlan;
  final GetRemindersUseCase getReminders;
  final ConfirmReminderUseCase confirmReminder;
  final CareContextStore careContextStore;

  new({
    required this.getHydrationPlan,
    required this.configureHydrationPlan,
    required this.getReminders,
    required this.confirmReminder,
    required this.careContextStore,
  }) {
    load();
    // Reminders are issued to the wristband along the day, so the glass waiting for confirmation is refreshed
    _autoRefresh = Timer.periodic(_autoRefreshInterval, (_) {
      if (!_state.isLoading && !_state.isSaving && !_state.isRegisteringGlass) _refresh();
    });
  }

  static const _autoRefreshInterval = Duration(seconds: 30);
  late final Timer _autoRefresh;

  // Whose data this screen shows: the signed-in account and the person under its care
  late final CareContext _careContext = careContextStore.require();

  HydrationState _state = const HydrationState();
  HydrationState get state => _state;

  bool _disposed = false;

  @override
  RoutineMessage? get message => _state.message;

  Future<void> load() async {
    _emit(_state.copyWith(isLoading: true, errorMessage: () => null));
    await _refresh();
  }

  /// "Registrar vaso tomado": confirms the reminder waiting on the wristband, which the plan counts as a glass.
  Future<void> registerGlass() async {
    final glass = _state.dueGlass;
    if (glass == null || _state.isRegisteringGlass) return;
    _emit(_state.copyWith(isRegisteringGlass: true));
    try {
      await confirmReminder.execute(glass.id);
      _emit(_state.copyWith(message: () => const RoutineMessage(RoutineNotice.glassRegistered)));
      await _refresh();
    } catch (e) {
      _emit(_state.copyWith(message: () => RoutineMessage.failure(e, RoutineNotice.registerGlass)));
    }
    _emit(_state.copyWith(isRegisteringGlass: false));
  }

  Future<void> _refresh() async {
    final personUnderCareId = _careContext.careRecipientProfileId;
    final (startOfDay, startOfTomorrow) = todayBounds(DateTime.now());
    // Without the reminders the plan still shows, just without the glass to confirm
    final reminders = orNullOnError(
      getReminders.execute(personUnderCareId, from: startOfDay, to: startOfTomorrow, type: ReminderType.hydration),
    );
    try {
      final plan = await getHydrationPlan.execute(personUnderCareId);
      final todayReminders = await reminders ?? const [];
      _emit(
        _state.copyWith(
          isLoading: false,
          isLoaded: true,
          errorMessage: () => null,
          plan: () => plan,
          // A change being saved keeps the control where the user left it
          settings: _state.isSaving ? null : (plan != null ? HydrationSettings.of(plan) : HydrationSettings.defaults),
          todayReminders: todayReminders,
        ),
      );
    } catch (e) {
      _emit(
        _state.copyWith(isLoading: false, errorMessage: () => RoutineMessage.failure(e, RoutineNotice.loadHydration)),
      );
    }
  }

  void setActive(bool active) => _save((settings) => settings.copyWith(active: active));

  void setDailyGoal(int glasses) => _save((settings) => settings.copyWith(dailyGoalGlasses: glasses));

  void setInterval(int hours) => _save((settings) => settings.copyWith(intervalHours: hours));

  void setRespectSleepWindow(bool respect) => _save((settings) => settings.copyWith(respectSleepWindow: respect));

  @override
  void onMessageShown() {
    _emit(_state.copyWith(message: () => null));
  }

  /// The platform replaces the whole plan on every change, so the four settings are always sent.
  /// The control moves at once and goes back if the platform rejects the change.
  Future<void> _save(HydrationSettings Function(HydrationSettings settings) change) async {
    if (_state.isSaving) return;
    final previous = _state.settings;
    final updated = change(previous);
    _emit(_state.copyWith(settings: updated, isSaving: true));
    try {
      final plan = await configureHydrationPlan.execute(
        personUnderCareId: _careContext.careRecipientProfileId,
        active: updated.active,
        dailyGoalGlasses: updated.dailyGoalGlasses,
        intervalHours: updated.intervalHours,
        respectSleepWindow: updated.respectSleepWindow,
      );
      _emit(_state.copyWith(plan: () => plan, settings: HydrationSettings.of(plan), isSaving: false));
      // Switching the plan or its interval replaces the pending reminders
      await _refresh();
    } catch (e) {
      _emit(
        _state.copyWith(
          settings: previous,
          isSaving: false,
          message: () => RoutineMessage.failure(e, RoutineNotice.saveHydration),
        ),
      );
    }
  }

  void _emit(HydrationState state) {
    // A request can finish after the user has left the screen
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _autoRefresh.cancel();
    super.dispose();
  }
}
