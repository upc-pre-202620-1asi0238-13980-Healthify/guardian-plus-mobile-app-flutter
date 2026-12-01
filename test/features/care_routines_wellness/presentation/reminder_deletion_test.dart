import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/care_routines_wellness_dependencies.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/activity/activity_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/activity/activity_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication/medication_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication/medication_view_model.dart';
import 'package:guardian_plus_app/features/subscriptions/application/entitlement_store.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../subscriptions/fakes.dart';

/// Today's reminders of the platform, answered from memory; a DELETE cancels the reminder as the platform does.
class _FakePlatform {
  final List<Map<String, dynamic>> reminders = [];
  final List<http.Request> requests = [];
  bool rejectDeletes = false;

  void install() {
    final client = ApiClient(client: MockClient(_answer), baseUrl: 'https://api.test/api/v1/');
    getIt
      ..registerSingleton<ApiClient>(client)
      ..registerSingleton<EntitlementStore>(fakeEntitlementStore())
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

  void add(String id, {required String type, required String title, required int hour, String status = 'SCHEDULED'}) {
    final now = DateTime.now();
    reminders.add({
      'id': id,
      'personUnderCareId': 'elena',
      'type': type,
      'title': title,
      'scheduledTime': DateTime(now.year, now.month, now.day, hour).toUtc().toIso8601String(),
      'status': status,
    });
  }

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final path = request.url.path.replaceFirst('/api/v1/', '');
    return switch ((request.method, path)) {
      ('GET', 'reminders/citizen/elena') => _json(
        reminders.where((reminder) => reminder['type'] == request.url.queryParameters['type']).toList(),
      ),
      ('GET', 'reminders/citizen/elena/adherence') => _json({
        'type': request.url.queryParameters['type'],
        'due': 0,
        'confirmed': 0,
        'percentage': 0,
        'days': [],
      }),
      ('DELETE', final reminderPath) when reminderPath.startsWith('reminders/') => _cancel(
        reminderPath.substring('reminders/'.length),
      ),
      _ => _json({'message': 'Not found'}, 404),
    };
  }

  http.Response _cancel(String id) {
    if (rejectDeletes) return _json({'message': 'El recordatorio ya no está pendiente'}, 409);
    final reminder = reminders.firstWhere((reminder) => reminder['id'] == id);
    reminder['status'] = 'CANCELLED';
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

  Iterable<http.Request> deletes() => platform.requests.where((request) => request.method == 'DELETE');

  testWidgets('a pending dose is deleted after confirming, and a taken one cannot be', (tester) async {
    platform
      ..add('taken', type: 'MEDICATION', title: 'Metformina', hour: 0, status: 'CONFIRMED')
      ..add('later', type: 'MEDICATION', title: 'Losartán', hour: 23);

    await tester.pumpWidget(_app(MedicationPage(viewModel: getIt<MedicationViewModel>())));
    await tester.pumpAndSettle();

    // Only the pending dose offers to be deleted
    expect(find.byTooltip('Eliminar recordatorio'), findsOneWidget);

    await tester.tap(find.byTooltip('Eliminar recordatorio'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar Losartán?'), findsOneWidget);

    // Cancelling the dialog keeps the dose
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(deletes(), isEmpty);

    await tester.tap(find.byTooltip('Eliminar recordatorio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(deletes().single.url.path, '/api/v1/reminders/later');
    expect(find.text('Recordatorio eliminado'), findsOneWidget);
    expect(find.text('Losartán'), findsNothing);
    expect(find.text('Metformina'), findsOneWidget);
  });

  testWidgets('a dose the platform refuses to delete stays, with its reason', (tester) async {
    platform
      ..rejectDeletes = true
      ..add('later', type: 'MEDICATION', title: 'Losartán', hour: 23);

    await tester.pumpWidget(_app(MedicationPage(viewModel: getIt<MedicationViewModel>())));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Eliminar recordatorio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('El recordatorio ya no está pendiente'), findsOneWidget);
    expect(find.text('Losartán'), findsWidgets);
  });

  testWidgets('a pending activity block is taken out of the plan', (tester) async {
    platform
      ..add('done', type: 'PHYSICAL_ACTIVITY', title: 'Estiramientos', hour: 0, status: 'CONFIRMED')
      ..add('walk', type: 'PHYSICAL_ACTIVITY', title: 'Caminata', hour: 23);

    await tester.pumpWidget(_app(ActivityPage(viewModel: getIt<ActivityViewModel>())));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Eliminar recordatorio'), findsOneWidget);

    await tester.tap(find.byTooltip('Eliminar recordatorio'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar Caminata?'), findsOneWidget);
    await tester.tap(find.text('Eliminar'));
    await tester.pumpAndSettle();

    expect(deletes().single.url.path, '/api/v1/reminders/walk');
    expect(find.text('Recordatorio eliminado'), findsOneWidget);
    expect(find.text('Caminata'), findsNothing);
    expect(find.text('Estiramientos'), findsOneWidget);
  });
}
