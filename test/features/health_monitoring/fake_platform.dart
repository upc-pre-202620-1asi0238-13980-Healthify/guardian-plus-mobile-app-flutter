import 'dart:convert';

import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/get_adherence_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/get_reminders_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/adherence_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/reminder_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/repositories/adherence_repository_impl.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/repositories/reminder_repository_impl.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/upcoming/upcoming_routines_view_model.dart';
import 'package:guardian_plus_app/features/emergency_alerting/application/get_alert_history_use_case.dart';
import 'package:guardian_plus_app/features/emergency_alerting/infrastructure/remote/alert_api.dart';
import 'package:guardian_plus_app/features/emergency_alerting/infrastructure/repositories/alert_repository_impl.dart';
import 'package:guardian_plus_app/features/health_monitoring/health_monitoring_dependencies.dart';
import 'package:guardian_plus_app/features/subscriptions/application/entitlement_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../subscriptions/fakes.dart';

const careRecipientId = 'elena';

/// The Health Monitoring endpoints of the platform, answered from memory, so the tests go through the real
/// ApiClient, APIs, mappers, repositories, use cases and view models.
class FakePlatform {
  double heartRate = 78;
  double systolic = 118;
  bool platformDown = false;
  final List<Map<String, dynamic>> wearables = [];
  final List<Map<String, dynamic>> history = [];
  final List<http.Request> requests = [];
  // Reports the platform already holds, such as the weekly one it compiles every Sunday
  final List<Map<String, dynamic>> reports = [];
  // What Emergency Alerting and Care Routines answer for the weekly report; null fails that request
  int? alertsTriggered = 0;
  ({int due, int confirmed})? medicationDoses = (due: 0, confirmed: 0);
  // Today's reminders of Care Routines, for "Lo próximo" of the home
  final List<Map<String, dynamic>> reminders = [];

  /// Registers Health Monitoring in the app's service locator, talking to this platform, with the alert history
  /// and adherence use cases it borrows from the other contexts.
  void install({Set<String>? entitlements}) {
    final client = ApiClient(client: MockClient(_answer), baseUrl: 'https://api.test/api/v1/');
    getIt
      ..registerSingleton<ApiClient>(client)
      ..registerSingleton<GetAlertHistoryUseCase>(
        GetAlertHistoryUseCase(repository: AlertRepositoryImpl(api: AlertApi(client: client))),
      )
      ..registerSingleton<GetAdherenceUseCase>(
        GetAdherenceUseCase(repository: AdherenceRepositoryImpl(api: AdherenceApi(client: client))),
      )
      ..registerSingleton<GetRemindersUseCase>(
        GetRemindersUseCase(repository: ReminderRepositoryImpl(api: ReminderApi(client: client))),
      )
      ..registerFactory<UpcomingRoutinesViewModel>(
        () => UpcomingRoutinesViewModel(
          getReminders: getIt<GetRemindersUseCase>(),
          careContextStore: getIt<CareContextStore>(),
        ),
      )
      // Every plan gate open unless a test names the plan's entitlements
      ..registerSingleton<EntitlementStore>(fakeEntitlementStore(codes: entitlements))
      ..registerSingleton<CareContextStore>(
        CareContextStore()..save(const CareContext(
          userAccountId: 'maria',
          userFullName: 'María Rojas',
          careRecipientProfileId: careRecipientId,
          careRecipientName: 'Elena Rojas',
        )),
      );
    setupHealthMonitoring(getIt);
  }

  /// Adds a reminder of today at [hour]:[minute], as the platform's ReminderResource sends it.
  void addReminder({
    required String type,
    required String title,
    required int hour,
    int minute = 0,
    String status = 'SCHEDULED',
    String? dosage,
    String? instructions,
  }) {
    final now = DateTime.now();
    reminders.add({
      'id': 'rem${reminders.length}',
      'personUnderCareId': careRecipientId,
      'type': type,
      'title': title,
      'dosage': ?dosage,
      'instructions': ?instructions,
      'scheduledTime': DateTime(now.year, now.month, now.day, hour, minute).toUtc().toIso8601String(),
      'status': status,
    });
  }

  void addReading(String type, double value, DateTime at) {
    history.add({
      'id': 'r${history.length}',
      'vitalSignType': type,
      'value': value,
      'measuredAt': at.toUtc().toIso8601String(),
    });
  }

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    if (platformDown) return _json({'message': 'Servicio no disponible'}, 503);
    final path = request.url.path.replaceFirst('/api/v1/', '');
    return switch ((request.method, path)) {
      ('GET', 'vital-signs/live/$careRecipientId') => _json(_live()),
      ('GET', 'vital-signs/history/$careRecipientId') => _json(history),
      ('GET', 'wearable-devices/care-recipient/$careRecipientId') => _json(wearables),
      ('POST', 'wearable-devices') => _link(jsonDecode(request.body)),
      ('DELETE', final devicePath) when devicePath.startsWith('wearable-devices/') =>
        _unlink(devicePath.substring('wearable-devices/'.length)),
      ('POST', 'health-reports') => _compile(jsonDecode(request.body)),
      ('GET', 'health-reports/care-recipient/$careRecipientId') => _json(reports),
      ('GET', 'alerts') => _alerts(),
      ('GET', 'reminders/citizen/$careRecipientId') => _json(reminders),
      ('GET', 'reminders/citizen/$careRecipientId/adherence') => _adherence(request.url.queryParameters),
      _ => _json({'message': 'Not found'}, 404),
    };
  }

  http.Response _link(Map<String, dynamic> body) {
    if (wearables.any((device) => device['serialNumber'] == body['serialNumber'])) {
      return _json({'message': 'El número de serie ya está vinculado'}, 409);
    }
    final device = {...body, 'id': 'w${wearables.length}', 'linkedAt': DateTime.now().toUtc().toIso8601String()};
    wearables.add(device);
    return _json(device, 201);
  }

  http.Response _unlink(String id) {
    final index = wearables.indexWhere((device) => device['id'] == id);
    if (index < 0) return _json({'message': 'Dispositivo no encontrado'}, 404);
    return _json(wearables.removeAt(index));
  }

  /// Adds a report as the platform would send it; [signs] maps a type to (average, outOfRange, stability).
  void addReport({
    required String type,
    required DateTime start,
    required DateTime end,
    required Map<String, (double, int, String)> signs,
    DateTime? generatedAt,
  }) {
    reports.add(_report(
      type: type,
      start: start,
      end: end,
      generatedAt: generatedAt ?? DateTime.now(),
      summaries: [
        for (final MapEntry(key: metric, value: (average, outOfRange, stability)) in signs.entries)
          _summary(metric, average, average, average, 7, outOfRange, stability),
      ],
    ));
  }

  http.Response _alerts() {
    final total = alertsTriggered;
    if (total == null) return _json({'message': 'Servicio no disponible'}, 503);
    return _json({'content': [], 'page': 0, 'size': 1, 'totalElements': total, 'totalPages': total});
  }

  http.Response _adherence(Map<String, String> query) {
    final doses = medicationDoses;
    if (doses == null) return _json({'message': 'Servicio no disponible'}, 503);
    return _json({
      'type': query['type'],
      'from': query['from'],
      'to': query['to'],
      'due': doses.due,
      'confirmed': doses.confirmed,
      'percentage': doses.due == 0 ? 0 : (doses.confirmed * 100 / doses.due).round(),
      'days': [],
    });
  }

  // Same rules as the platform: the period's readings by sign, judged against the live ranges
  http.Response _compile(Map<String, dynamic> body) {
    final start = DateTime.parse(body['periodStart']);
    final end = DateTime.parse(body['periodEnd']);
    final ranges = {
      for (final sign in _live()['vitalSigns'] as List)
        sign['vitalSignType']: (sign['normalMinimum'], sign['normalMaximum']),
    };
    final byType = <String, List<double>>{};
    for (final reading in history) {
      final day = DateTime.parse(reading['measuredAt']).toLocal();
      final date = DateTime(day.year, day.month, day.day);
      if (date.isBefore(start) || date.isAfter(end)) continue;
      byType.putIfAbsent(reading['vitalSignType'], () => []).add((reading['value'] as num).toDouble());
    }
    if (byType.isEmpty) {
      return _json({'message': 'No hay lecturas de signos vitales en el período seleccionado'}, 422);
    }
    final summaries = [
      for (final MapEntry(key: metric, value: values) in byType.entries)
        () {
          final (min, max) = ranges[metric]!;
          final outOfRange = values.where((value) => value < min || value > max).length;
          return _summary(
            metric,
            values.reduce((a, b) => a + b) / values.length,
            values.reduce((a, b) => a < b ? a : b),
            values.reduce((a, b) => a > b ? a : b),
            values.length,
            outOfRange,
            outOfRange == 0 ? 'STABLE' : (outOfRange > 3 ? 'RECURRENT' : 'UNSTABLE'),
          );
        }(),
    ];
    final report = _report(type: 'ON_DEMAND', start: start, end: end, generatedAt: DateTime.now(), summaries: summaries);
    return _json(report, 201);
  }

  Map<String, dynamic> _report({
    required String type,
    required DateTime start,
    required DateTime end,
    required DateTime generatedAt,
    required List<Map<String, dynamic>> summaries,
  }) {
    String date(DateTime day) => day.toIso8601String().substring(0, 10);
    return {
      'id': 'report${reports.length}-${requests.length}',
      'careRecipientProfileId': careRecipientId,
      'reportType': type,
      'periodStart': date(start),
      'periodEnd': date(end),
      'summaries': summaries,
      'recurrentAnomaliesCount': summaries.where((summary) => summary['stabilityIndex'] == 'RECURRENT').length,
      'clinicallyStable': summaries.every((summary) => summary['stabilityIndex'] == 'STABLE'),
      'generatedAt': generatedAt.toUtc().toIso8601String(),
    };
  }

  static Map<String, dynamic> _summary(
    String metric,
    double average,
    double min,
    double max,
    int readings,
    int outOfRange,
    String stability,
  ) => {
    'metricType': metric,
    'averageValue': average,
    'minValue': min,
    'maxValue': max,
    'readingsCount': readings,
    'outOfRangeCount': outOfRange,
    'stabilityIndex': stability,
  };

  Map<String, dynamic> _live() {
    final measuredAt = DateTime.now().subtract(const Duration(minutes: 1)).toUtc().toIso8601String();
    Map<String, dynamic> sign(String type, double value, double min, double max) => {
      'vitalSignId': type,
      'vitalSignType': type,
      'vitalSignTypeName': type,
      'unit': '',
      'value': value,
      'measuredAt': measuredAt,
      'normalMinimum': min,
      'normalMaximum': max,
      'classification': value < min ? 'BELOW_RANGE' : (value > max ? 'ABOVE_RANGE' : 'WITHIN_RANGE'),
      'liveSignal': true,
    };
    return {
      'careRecipientProfileId': careRecipientId,
      'retrievedAt': DateTime.now().subtract(const Duration(minutes: 2)).toUtc().toIso8601String(),
      'vitalSigns': [
        sign('HR', heartRate, 60, 100),
        sign('BP_SYS', systolic, 90, 140),
        sign('BP_DIA', 76, 60, 90),
        sign('SPO2', 98, 92, 100),
        sign('TEMP', 36.6, 36, 37.5),
        sign('RESP_RATE', 16, 12, 20),
      ],
    };
  }

  static http.Response _json(Object body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});
}
