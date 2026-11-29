import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/network/api_exception.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/medication_stock.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_status.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_type.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication/medication_state.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routine_category.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routines_state.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';

final _now = DateTime(2026, 11, 28, 13, 30);

Reminder _reminder(
  String id, {
  ReminderType type = ReminderType.medication,
  ReminderStatus status = ReminderStatus.scheduled,
  int hour = 14,
}) {
  return Reminder(
    id: id,
    personUnderCareId: 'elena',
    type: type,
    title: id,
    scheduledTime: DateTime(2026, 11, 28, hour),
    status: status,
  );
}

MedicationStock _stock(String name, double days, {bool restock = false}) {
  return MedicationStock(
    id: name,
    medicationName: name,
    dosage: null,
    remainingDoses: 10,
    dailyConsumption: 1,
    packageSize: 30,
    remainingDaysOfSupply: days,
    estimatedDepletionDate: null,
    restockRecommended: restock,
  );
}

void main() {
  final es = lookupAppLocalizations(const Locale('es'));

  group('RoutinesState', () {
    final state = RoutinesState(
      now: _now,
      todayReminders: [
        _reminder('done', status: ReminderStatus.confirmed, hour: 8),
        _reminder('missed', status: ReminderStatus.missed, hour: 9),
        _reminder('later', hour: 18),
        _reminder('soon', status: ReminderStatus.issued, hour: 14),
        _reminder('walk', type: ReminderType.physicalActivity, status: ReminderStatus.confirmed, hour: 10),
        // Neither counts: hydration follows its own plan and a cancelled reminder is no longer due
        _reminder('water', type: ReminderType.hydration, hour: 15),
        _reminder('cancelled', status: ReminderStatus.cancelled, hour: 16),
      ],
    );

    test('counts the day without hydration nor cancelled reminders', () {
      expect(state.today.total, 5);
      expect(state.today.completed, 2);
      expect(state.today.missed, 1);
      expect(state.today.pending, 2);
      expect(state.today.percentage, 40);
    });

    test('the next routine is the earliest pending one', () {
      expect(state.nextReminder?.id, 'soon');
    });

    test('counts each routine on its own', () {
      final medication = state.countOf(ReminderType.medication);
      expect((medication.total, medication.pending), (4, 2));
      expect(state.countOf(ReminderType.physicalActivity).percentage, 100);
    });

    test('the stock summary names the medication that runs out first, in whole days rounded up', () {
      final withStocks = RoutinesState(
        now: _now,
        medicationStocks: [_stock('Metformina', 12), _stock('Losartán', 0.4, restock: true)],
      );

      expect(withStocks.lowestStock?.medicationName, 'Losartán');
      final summary = withStocks.summaryOf(es, RoutineCategory.stock);
      expect(summary.detail, 'Losartán para 1 día');
      expect(summary.badge, 'Reponer');
    });
  });

  group('MedicationState', () {
    test('the next dose is the one issued, and reissued ones wait for review', () {
      final state = MedicationState(
        now: _now,
        todayReminders: [
          _reminder('evening', hour: 20),
          _reminder('reissued', status: ReminderStatus.reissued, hour: 12),
          _reminder('taken', status: ReminderStatus.confirmed, hour: 8),
        ],
      );

      expect(state.doses.map((dose) => dose.id), ['taken', 'reissued', 'evening']);
      expect(state.takenCount, 1);
      expect(state.nextDose?.id, 'reissued');
      expect(state.unconfirmedDoses.map((dose) => dose.id), ['reissued']);
    });
  });

  group('RoutineMessage', () {
    test('prefers the platform\'s own reason', () {
      final message = RoutineMessage.failure(
        const ApiException('La dosis aún no fue emitida'),
        RoutineNotice.updateDose,
      );

      expect(message.text(es), 'La dosis aún no fue emitida');
    });

    test('says what failed when the answer has no reason', () {
      final message = RoutineMessage.failure(const FormatException('bad json'), RoutineNotice.updateDose);

      expect(message.text(es), 'No se pudo actualizar la toma');
    });
  });
}
