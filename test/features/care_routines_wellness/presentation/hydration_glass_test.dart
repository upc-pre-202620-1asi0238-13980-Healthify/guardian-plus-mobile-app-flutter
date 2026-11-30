import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/care_routines_wellness_dependencies.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/hydration/hydration_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/hydration/hydration_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The hydration plan and its reminders, answered from memory: as on the platform, the glasses of the day
/// are the hydration reminders confirmed.
class _FakePlatform {
  final List<Map<String, dynamic>> reminders = [];
  final List<http.Request> requests = [];

  void install() {
    final client = ApiClient(client: MockClient(_answer), baseUrl: 'https://api.test/api/v1/');
    getIt
      ..registerSingleton<ApiClient>(client)
      ..registerSingleton<CareContextStore>(
        CareContextStore()..save(const CareContext(
          userAccountId: 'maria',
          userFullName: 'María Rojas',
          careRecipientProfileId: 'elena',
          careRecipientName: 'Elena Rojas',
        )),
      );
    setupCareRoutinesWellness(getIt);
  }

  void add(String id, {required int hour, required String status}) {
    final now = DateTime.now();
    reminders.add({
      'id': id,
      'personUnderCareId': 'elena',
      'type': 'HYDRATION',
      'scheduledTime': DateTime(now.year, now.month, now.day, hour).toUtc().toIso8601String(),
      'status': status,
    });
  }

  int get _glasses => reminders.where((reminder) => reminder['status'] == 'CONFIRMED').length;

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final path = request.url.path.replaceFirst('/api/v1/', '');
    return switch ((request.method, path)) {
      ('GET', 'hydration-plans/citizen/elena') => _json({
        'id': 'h1',
        'personUnderCareId': 'elena',
        'active': true,
        'dailyGoalGlasses': 6,
        'intervalHours': 2,
        'respectSleepWindow': false,
        'sleepWindowStart': '22:00:00',
        'sleepWindowEnd': '07:00:00',
        'glassesConsumedToday': _glasses,
        'remainingGlassesToday': 6 - _glasses,
        'nextReminderAt': null,
      }),
      ('GET', 'reminders/citizen/elena') => _json(reminders),
      ('PUT', final confirmPath) when confirmPath.endsWith('/confirm') => _confirm(confirmPath.split('/')[1]),
      _ => _json({'message': 'Not found'}, 404),
    };
  }

  http.Response _confirm(String id) {
    final reminder = reminders.firstWhere((reminder) => reminder['id'] == id);
    reminder['status'] = 'CONFIRMED';
    return _json(reminder);
  }

  http.Response _json(Object body, [int status = 200]) {
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});
  }
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: GuardianTheme.light(),
  home: home,
);

void main() {
  late _FakePlatform platform;

  setUp(() {
    platform = _FakePlatform()..install();
  });

  tearDown(() => getIt.reset());

  testWidgets('the glass waiting on the wristband is logged and counts towards the goal', (tester) async {
    platform
      ..add('g1', hour: 0, status: 'CONFIRMED')
      ..add('g2', hour: 1, status: 'ISSUED');

    await tester.pumpWidget(_app(HydrationPage(viewModel: getIt<HydrationViewModel>())));
    await tester.pumpAndSettle();

    expect(find.text('Faltan 5 vasos'), findsOneWidget);
    expect(find.text('El recordatorio de las 01:00 espera confirmación'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Registrar vaso tomado'));
    await tester.pumpAndSettle();

    expect(
      platform.requests.where((request) => request.method == 'PUT').single.url.path,
      '/api/v1/reminders/g2/confirm',
    );
    expect(find.text('Vaso registrado'), findsOneWidget);
    expect(find.text('Faltan 4 vasos'), findsOneWidget);
    // Nothing else is waiting, so the button goes away
    expect(find.widgetWithText(FilledButton, 'Registrar vaso tomado'), findsNothing);
  });

  testWidgets('without a reminder issued there is no glass to log', (tester) async {
    platform.add('g1', hour: 23, status: 'SCHEDULED');

    await tester.pumpWidget(_app(HydrationPage(viewModel: getIt<HydrationViewModel>())));
    await tester.pumpAndSettle();

    expect(find.text('Faltan 6 vasos'), findsOneWidget);
    expect(find.text('Registrar vaso tomado'), findsNothing);
  });
}
