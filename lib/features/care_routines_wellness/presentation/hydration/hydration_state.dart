import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/hydration_plan.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';

/// What the settings show; before the first plan exists, the defaults the first change will create.
class HydrationSettings {
  final bool active;
  final int dailyGoalGlasses;
  final int intervalHours;
  final bool respectSleepWindow;

  const new({
    required this.active,
    required this.dailyGoalGlasses,
    required this.intervalHours,
    required this.respectSleepWindow,
  });

  // The platform has no default plan (404 until the first configuration) and the API does not suggest one, so
  // these are the prototype's values: paused until the family turns it on. Once a plan exists, its values rule.
  static const defaults = HydrationSettings(
    active: false,
    dailyGoalGlasses: 6,
    intervalHours: 2,
    respectSleepWindow: true,
  );

  factory HydrationSettings.of(HydrationPlan plan) {
    return HydrationSettings(
      active: plan.active,
      dailyGoalGlasses: plan.dailyGoalGlasses,
      intervalHours: plan.intervalHours,
      respectSleepWindow: plan.respectSleepWindow,
    );
  }

  HydrationSettings copyWith({bool? active, int? dailyGoalGlasses, int? intervalHours, bool? respectSleepWindow}) {
    return HydrationSettings(
      active: active ?? this.active,
      dailyGoalGlasses: dailyGoalGlasses ?? this.dailyGoalGlasses,
      intervalHours: intervalHours ?? this.intervalHours,
      respectSleepWindow: respectSleepWindow ?? this.respectSleepWindow,
    );
  }
}

class HydrationState {
  const new({
    this.isLoading = false,
    this.isLoaded = false,
    this.errorMessage,
    this.plan,
    this.settings = HydrationSettings.defaults,
    this.isSaving = false,
    this.todayReminders = const [],
    this.isRegisteringGlass = false,
    this.message,
  });

  final bool isLoading;
  final bool isLoaded;
  final RoutineMessage? errorMessage;
  // Null while the family has not configured a plan yet
  final HydrationPlan? plan;
  final HydrationSettings settings;
  final bool isSaving;
  // Today's hydration reminders; a glass counts once its reminder is confirmed
  final List<Reminder> todayReminders;
  final bool isRegisteringGlass;
  final RoutineMessage? message;

  /// The reminder already sent to the wristband and still waiting for the glass, if any. The platform only
  /// accepts confirming a reminder once it was issued.
  Reminder? get dueGlass {
    final due = todayReminders.where((reminder) => reminder.canBeConfirmed).toList()
      ..sort((a, b) => a.scheduledTime.compareTo(b.scheduledTime));
    return due.firstOrNull;
  }

  // Nullable fields take a function, so copyWith can also set them back to null
  HydrationState copyWith({
    bool? isLoading,
    bool? isLoaded,
    ValueGetter<RoutineMessage?>? errorMessage,
    ValueGetter<HydrationPlan?>? plan,
    HydrationSettings? settings,
    bool? isSaving,
    List<Reminder>? todayReminders,
    bool? isRegisteringGlass,
    ValueGetter<RoutineMessage?>? message,
  }) {
    return HydrationState(
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      plan: plan != null ? plan() : this.plan,
      settings: settings ?? this.settings,
      isSaving: isSaving ?? this.isSaving,
      todayReminders: todayReminders ?? this.todayReminders,
      isRegisteringGlass: isRegisteringGlass ?? this.isRegisteringGlass,
      message: message != null ? message() : this.message,
    );
  }
}
