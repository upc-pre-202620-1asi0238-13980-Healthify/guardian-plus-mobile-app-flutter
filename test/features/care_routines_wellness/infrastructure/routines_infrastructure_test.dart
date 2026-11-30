import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/recurrence_frequency.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/register_medication_stock_request.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_status.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_type.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/schedule_reminder_request.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/sleep_classification.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/activity_monitor_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/adherence_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/hydration_plan_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/medication_stock_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/reminder_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/sleep_cycle_record_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/repositories/activity_monitor_repository_impl.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/repositories/adherence_repository_impl.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/repositories/hydration_plan_repository_impl.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/repositories/medication_stock_repository_impl.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/repositories/reminder_repository_impl.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/repositories/sleep_cycle_record_repository_impl.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Shaped like the platform's ReminderResource
Map<String, dynamic> _reminderJson({String status = 'ISSUED', String type = 'MEDICATION'}) => {
  'id': 'r1',
  'seriesId': 's1',
  'personUnderCareId': 'elena',
  'type': type,
  'title': 'Losartán',
  'dosage': '50 mg',
  'instructions': 'Después del almuerzo',
  'location': null,
  'durationMinutes': null,
  'scheduledTime': '2026-11-28T19:00:00Z',
  'leadTimeMinutes': null,
  'notifyAt': '2026-11-28T19:00:00Z',
  'recurrence': {'frequency': 'DAILY', 'daysOfWeek': null},
  'medicationStockId': 'm1',
  'issuedAt': '2026-11-28T19:00:00Z',
  'confirmedAt': null,
  'status': status,
  'reissueCount': 0,
};

const _sleepJson = {
  'id': 'n1',
  'personUnderCareId': 'elena',
  'startTime': '2026-11-27T03:48:00Z',
  'endTime': '2026-11-27T11:36:00Z',
  'durationMinutes': 468,
  'interruptionCount': 6,
  'continuityScore': 62,
  'classification': 'FRAGMENTED',
};

void main() {
  final requests = <http.Request>[];

  ApiClient answering(Object? body, {int status = 200}) {
    return ApiClient(
      baseUrl: 'https://api.test/',
      client: MockClient((request) async {
        requests.add(request);
        return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
      }),
    );
  }

  ApiClient notFound() => answering({'message': 'Not found'}, status: 404);

  setUp(requests.clear);

  group('ReminderRepositoryImpl', () {
    test('reads the reminders of a day, with the dates in UTC', () async {
      final repository = ReminderRepositoryImpl(api: ReminderApi(client: answering([_reminderJson()])));

      final reminders = await repository.getReminders(
        'elena',
        from: DateTime.utc(2026, 11, 28, 5),
        to: DateTime.utc(2026, 11, 29, 5),
        type: ReminderType.medication,
      );

      expect(requests.single.url.path, '/reminders/citizen/elena');
      expect(requests.single.url.queryParameters, {
        'from': '2026-11-28T05:00:00.000Z',
        'to': '2026-11-29T05:00:00.000Z',
        'type': 'MEDICATION',
      });
      final reminder = reminders.single;
      expect(reminder.type, ReminderType.medication);
      expect(reminder.status, ReminderStatus.issued);
      expect(reminder.leadTimeMinutes, 0);
      expect(reminder.canBeConfirmed, isTrue);
    });

    test('schedules a reminder without the blank optional texts', () async {
      final repository = ReminderRepositoryImpl(api: ReminderApi(client: answering(_reminderJson())));

      await repository.scheduleReminder(
        ScheduleReminderRequest(
          personUnderCareId: 'elena',
          type: ReminderType.medication,
          scheduledTime: DateTime.utc(2026, 11, 29, 13),
          title: '  Losartán ',
          dosage: '   ',
          frequency: RecurrenceFrequency.weekly,
          daysOfWeek: const {DateTime.monday, DateTime.friday},
        ),
      );

      final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
      expect(requests.single.method, 'POST');
      expect(body['title'], 'Losartán');
      expect(body.containsKey('dosage'), isFalse);
      expect(body.containsKey('medicationStockId'), isFalse);
      expect(body['scheduledTime'], '2026-11-29T13:00:00.000Z');
      expect(body['recurrence'], {
        'frequency': 'WEEKLY',
        'daysOfWeek': ['MONDAY', 'FRIDAY'],
      });
    });

    test('links a medication dose to its stock', () async {
      final repository = ReminderRepositoryImpl(api: ReminderApi(client: answering(_reminderJson())));

      await repository.scheduleReminder(
        ScheduleReminderRequest(
          personUnderCareId: 'elena',
          type: ReminderType.medication,
          scheduledTime: DateTime.utc(2026, 11, 29, 13),
          title: 'Losartán',
          medicationStockId: 'm1',
        ),
      );

      final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
      expect(body['medicationStockId'], 'm1');
    });

    test('confirms and marks as missed through their own endpoints', () async {
      final repository = ReminderRepositoryImpl(
        api: ReminderApi(client: answering(_reminderJson(status: 'CONFIRMED'))),
      );

      expect((await repository.confirmReminder('r1')).status, ReminderStatus.confirmed);
      await repository.markReminderAsMissed('r1');

      expect(requests.map((request) => '${request.method} ${request.url.path}'), [
        'PUT /reminders/r1/confirm',
        'PUT /reminders/r1/miss',
      ]);
    });
  });

  group('AdherenceRepositoryImpl', () {
    test('asks for plain dates and reads every day of the period', () async {
      final repository = AdherenceRepositoryImpl(
        api: AdherenceApi(
          client: answering({
            'type': 'MEDICATION',
            'from': '2026-11-22',
            'to': '2026-11-28',
            'due': 4,
            'confirmed': 3,
            'percentage': 75,
            'days': [
              {'date': '2026-11-27', 'due': 2, 'confirmed': 1, 'percentage': 50},
              {'date': '2026-11-28', 'due': 2, 'confirmed': 2, 'percentage': 100},
            ],
          }),
        ),
      );

      final adherence = await repository.getAdherence(
        personUnderCareId: 'elena',
        type: ReminderType.medication,
        from: DateTime(2026, 11, 22),
        to: DateTime(2026, 11, 28),
      );

      expect(requests.single.url.queryParameters, {'type': 'MEDICATION', 'from': '2026-11-22', 'to': '2026-11-28'});
      expect(adherence.percentage, 75);
      expect(adherence.hasDueReminders, isTrue);
      expect(adherence.days.map((day) => day.percentage), [50, 100]);
    });
  });

  group('the optional sections', () {
    test('a hydration plan not configured yet reads as none', () async {
      final repository = HydrationPlanRepositoryImpl(api: HydrationPlanApi(client: notFound()));

      expect(await repository.getHydrationPlan('elena'), isNull);
    });

    test('an activity monitor without telemetry yet reads as none', () async {
      final repository = ActivityMonitorRepositoryImpl(api: ActivityMonitorApi(client: notFound()));

      expect(await repository.getActivityMonitor('elena'), isNull);
    });

    test('any other failure still reaches the screen', () async {
      final repository = HydrationPlanRepositoryImpl(
        api: HydrationPlanApi(client: answering({'message': 'Down'}, status: 500)),
      );

      expect(repository.getHydrationPlan('elena'), throwsA(anything));
    });

    test('reads the hydration plan with today\'s progress', () async {
      final repository = HydrationPlanRepositoryImpl(
        api: HydrationPlanApi(
          client: answering({
            'id': 'h1',
            'personUnderCareId': 'elena',
            'active': true,
            'dailyGoalGlasses': 8,
            'intervalHours': 2,
            'respectSleepWindow': true,
            'sleepWindowStart': '22:00:00',
            'sleepWindowEnd': '07:00:00',
            'glassesConsumedToday': 4,
            'remainingGlassesToday': 4,
            'nextReminderAt': '2026-11-28T20:00:00Z',
          }),
        ),
      );

      final plan = (await repository.getHydrationPlan('elena'))!;

      expect(plan.progressPercentage, 50);
      expect(plan.goalReached, isFalse);
      expect((plan.sleepWindowStart?.hour, plan.sleepWindowStart?.minute), (22, 0));
    });
  });

  group('SleepCycleRecordRepositoryImpl', () {
    test('keeps the most recent night first and its classification from the platform', () async {
      final older = {..._sleepJson, 'id': 'n0', 'endTime': '2026-11-26T11:30:00Z', 'classification': 'REGULAR'};
      final repository = SleepCycleRecordRepositoryImpl(
        api: SleepCycleRecordApi(client: answering([older, _sleepJson])),
      );

      final nights = await repository.getSleepCycleRecords('elena');

      expect(nights.map((night) => night.id), ['n1', 'n0']);
      expect(nights.first.classification, SleepClassification.fragmented);
      expect(nights.first.interruptionCount, 6);
    });
  });

  group('MedicationStockRepositoryImpl', () {
    test('rounds a partial day of supply up', () async {
      final repository = MedicationStockRepositoryImpl(
        api: MedicationStockApi(
          client: answering([
            {
              'id': 'm1',
              'personUnderCareId': 'elena',
              'medicationName': 'Losartán',
              'dosage': '50 mg',
              'remainingDoses': 1,
              'dailyConsumption': 2,
              'packageSize': 30,
              'lastAcquisitionDate': null,
              'remainingDaysOfSupply': 0.5,
              'estimatedDepletionDate': '2026-11-28',
              'restockRecommended': true,
            },
          ]),
        ),
      );

      final stock = (await repository.getMedicationStocks('elena')).single;

      expect(stock.wholeDaysOfSupply, 1);
      expect(stock.packagePercentage, 3);
    });

    test('registers a stock without the blank dosage nor the doses at hand left empty', () async {
      final repository = MedicationStockRepositoryImpl(
        api: MedicationStockApi(
          client: answering({
            'id': 'm2',
            'personUnderCareId': 'elena',
            'medicationName': 'Metformina',
            'dosage': null,
            'remainingDoses': 30,
            'dailyConsumption': 0.5,
            'packageSize': 30,
            'lastAcquisitionDate': null,
            'remainingDaysOfSupply': 60,
            'estimatedDepletionDate': '2027-01-28',
            'restockRecommended': false,
          }),
        ),
      );

      final stock = await repository.registerMedicationStock(
        const RegisterMedicationStockRequest(
          personUnderCareId: 'elena',
          medicationName: ' Metformina ',
          dosage: '  ',
          dailyConsumption: 0.5,
          packageSize: 30,
        ),
      );

      expect(requests.single.method, 'POST');
      expect(requests.single.url.path, '/medication-stocks');
      expect(jsonDecode(requests.single.body), {
        'personUnderCareId': 'elena',
        'medicationName': 'Metformina',
        'dailyConsumption': 0.5,
        'packageSize': 30,
      });
      expect(stock.id, 'm2');
      expect(stock.remainingDoses, 30);
    });

    test('registers the doses at hand when the family enters them', () async {
      final repository = MedicationStockRepositoryImpl(api: MedicationStockApi(client: answering({
              'id': 'm1',
              'personUnderCareId': 'elena',
              'medicationName': 'Losartán',
              'dosage': '50 mg',
              'remainingDoses': 1,
              'dailyConsumption': 2,
              'packageSize': 30,
              'lastAcquisitionDate': null,
              'remainingDaysOfSupply': 0.5,
              'estimatedDepletionDate': '2026-11-28',
              'restockRecommended': true,
            })));

      await repository.registerMedicationStock(
        const RegisterMedicationStockRequest(
          personUnderCareId: 'elena',
          medicationName: 'Losartán',
          dosage: '50 mg',
          dailyConsumption: 2,
          packageSize: 30,
          initialDoses: 0,
        ),
      );

      final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
      expect(body['dosage'], '50 mg');
      expect(body['initialDoses'], 0);
    });
  });
}
