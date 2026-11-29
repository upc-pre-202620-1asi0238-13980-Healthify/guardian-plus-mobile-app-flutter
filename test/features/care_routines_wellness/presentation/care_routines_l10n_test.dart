import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/get_sleep_cycle_records_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/sleep_classification.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/sleep_cycle_record.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/sleep_cycle_record_repository.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_labels.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/sleep/sleep_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/sleep/sleep_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';

class _FakeSleepRepository implements SleepCycleRecordRepository {
  final List<SleepCycleRecord> nights;

  _FakeSleepRepository(this.nights);

  @override
  Future<List<SleepCycleRecord>> getSleepCycleRecords(String personUnderCareId, {DateTime? from}) async => nights;
}

SleepCycleRecord _night({required int interruptions, required SleepClassification classification}) {
  final end = DateTime.now().subtract(const Duration(hours: 1));
  return SleepCycleRecord(
    id: 'n1',
    startTime: end.subtract(const Duration(hours: 7)),
    endTime: end,
    durationMinutes: 420,
    interruptionCount: interruptions,
    continuityScore: 62,
    classification: classification,
  );
}

void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));

  Widget app(Locale locale, Widget child) {
    return MaterialApp(
      theme: GuardianTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }

  SleepViewModel sleepViewModel(List<SleepCycleRecord> nights) {
    final store = CareContextStore()
      ..save(
        const CareContext(
          userAccountId: 'maria',
          userFullName: 'María Rojas',
          careRecipientProfileId: 'elena',
          careRecipientName: 'Elena Rojas',
        ),
      );
    return SleepViewModel(
      getSleepCycleRecords: GetSleepCycleRecordsUseCase(repository: _FakeSleepRepository(nights)),
      careContextStore: store,
    );
  }

  group('labels', () {
    test('time until the next routine', () {
      final now = DateTime(2026, 11, 28, 13, 35);
      expect(timeUntil(es, DateTime(2026, 11, 28, 14), now), 'EN 25 MIN');
      expect(timeUntil(en, DateTime(2026, 11, 28, 15, 55), now), 'IN 2 H 20 MIN');
      expect(timeUntil(es, now, now), 'AHORA');
    });

    test('lead times, with their plurals', () {
      expect(leadTimeLabel(es, 60), 'Aviso 1 hora antes');
      expect(leadTimeLabel(es, 120), 'Aviso 2 horas antes');
      expect(leadTimeLabel(en, 1440), 'Notice 1 day before');
      expect(leadTimeLabel(en, 0), 'No advance notice');
    });

    test('relative times', () {
      final now = DateTime(2026, 11, 28, 13);
      expect(relativeTime(es, now.subtract(const Duration(minutes: 3)), now), 'Hace 3 min');
      expect(relativeTime(en, now.subtract(const Duration(hours: 2)), now), '2 h ago');
    });

    testWidgets('dates follow the app language', (tester) async {
      // Date names come from the locale data Flutter loads with the app's localizations
      await tester.pumpWidget(app(const Locale('es'), const SizedBox()));
      final day = DateTime(2026, 4, 24);
      expect(formatDayAndMonth(es, day), '24 abr');
      expect(formatShortMonth(en, day), 'APR');
      expect(formatWeekdayAndDay(es, day), 'VIERNES 24');
      expect(formatShortWeekday(en, day), 'Fri');
      expect([for (var weekday = 1; weekday <= 7; weekday++) weekdayInitial(es, weekday)].join(), 'LMXJVSD');
      expect(dayLabel(en, DateTime(2026, 4, 25, 9), DateTime(2026, 4, 24, 20)), 'tomorrow');
    });

    test('notices with numbers', () {
      expect(const RoutineMessage(RoutineNotice.medicationRestocked, count: 30).text(es), contains('30 unidades'));
      expect(const RoutineMessage(RoutineNotice.doseScheduled, time: '08:00').text(en), 'Reminder scheduled for 08:00');
    });
  });

  group('SleepPage', () {
    testWidgets('a fragmented night shows its own number of interruptions', (tester) async {
      await tester.pumpWidget(
        app(
          const Locale('es'),
          SleepPage(
            viewModel: sleepViewModel([_night(interruptions: 7, classification: SleepClassification.fragmented)]),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sueño fragmentado detectado'), findsOneWidget);
      expect(find.text('Se registraron 7 interrupciones, más de 4. Observa si este patrón continúa.'), findsOneWidget);
      // The wording follows the platform's classification, not a threshold of the app
      expect(find.text('Con interrupciones'), findsOneWidget);
    });

    testWidgets('follows the app language', (tester) async {
      await tester.pumpWidget(
        app(
          const Locale('en'),
          SleepPage(viewModel: sleepViewModel([_night(interruptions: 1, classification: SleepClassification.regular)])),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sleep'), findsOneWidget);
      expect(find.text('Continuous sleep'), findsOneWidget);
      expect(find.text('Fragmented sleep detected'), findsNothing);
    });
  });
}
