import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/get_reminders_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_day.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routines_state.dart';

/// "Lo próximo" of the home: the next pending routine of the day and today's progress. Only today's reminders
/// are needed, so it asks for them alone instead of every section of the routines tab.
class UpcomingRoutinesViewModel extends ChangeNotifier {
  final GetRemindersUseCase getReminders;
  final CareContextStore careContextStore;

  new({required this.getReminders, required this.careContextStore}) {
    load();
    // Reminders are issued and confirmed on the wristband, so the day is refreshed periodically
    _autoRefresh = Timer.periodic(_autoRefreshInterval, (_) {
      if (!_state.isLoading) load();
    });
  }

  static const _autoRefreshInterval = Duration(seconds: 30);

  // Whose data this card shows: the person under the care of the signed-in account
  late final CareContext _careContext = careContextStore.require();

  late RoutinesState _state = RoutinesState(careRecipientName: _careContext.careRecipientName, now: DateTime.now());

  /// Same counting rules as the routines tab, so both show the same next routine and progress.
  RoutinesState get state => _state;

  late final Timer _autoRefresh;
  bool _disposed = false;

  Future<void> load() async {
    _emit(_state.copyWith(isLoading: true));
    final now = DateTime.now();
    final (startOfDay, startOfTomorrow) = todayBounds(now);
    try {
      final reminders = await getReminders.execute(
        _careContext.careRecipientProfileId,
        from: startOfDay,
        to: startOfTomorrow,
      );
      _emit(_state.copyWith(isLoading: false, isLoaded: true, todayReminders: reminders, now: DateTime.now()));
    } catch (_) {
      // The card is secondary on the home: it keeps the last day it had, or stays hidden until one arrives
      _emit(_state.copyWith(isLoading: false, now: DateTime.now()));
    }
  }

  void _emit(RoutinesState state) {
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
