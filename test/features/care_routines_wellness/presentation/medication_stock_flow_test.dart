import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/network/api_client.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/care_routines_wellness_dependencies.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication_form/medication_form_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication_form/medication_form_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/stock/stock_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/stock/stock_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The medication stocks and reminders of the platform, answered from memory, so the screens go through the
/// real ApiClient, APIs, repositories, use cases and view models.
class _FakePlatform {
  final List<Map<String, dynamic>> stocks = [];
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

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final path = request.url.path.replaceFirst('/api/v1/', '');
    return switch ((request.method, path)) {
      ('GET', 'medication-stocks/citizen/elena') => _json(stocks),
      ('POST', 'medication-stocks') => _register(jsonDecode(request.body)),
      ('POST', 'reminders') => _json(_reminder(jsonDecode(request.body)), 201),
      _ => _json({'message': 'Not found'}, 404),
    };
  }

  http.Response _register(Map<String, dynamic> body) {
    final packageSize = body['packageSize'] as int;
    final dailyConsumption = (body['dailyConsumption'] as num).toDouble();
    final remaining = (body['initialDoses'] as int?) ?? packageSize;
    final stock = {
      'id': 'm${stocks.length}',
      'personUnderCareId': body['personUnderCareId'],
      'medicationName': body['medicationName'],
      'dosage': body['dosage'],
      'remainingDoses': remaining,
      'dailyConsumption': dailyConsumption,
      'packageSize': packageSize,
      'lastAcquisitionDate': null,
      'remainingDaysOfSupply': remaining / dailyConsumption,
      'estimatedDepletionDate': null,
      'restockRecommended': false,
    };
    stocks.add(stock);
    return _json(stock, 201);
  }

  Map<String, dynamic> _reminder(Map<String, dynamic> body) => {
    ...body,
    'id': 'r1',
    'status': 'SCHEDULED',
    'recurrence': body['recurrence'],
  };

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

Finder _field(String label) {
  return find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
    matching: find.byType(TextFormField),
  );
}

void main() {
  late _FakePlatform platform;

  setUp(() {
    platform = _FakePlatform()..install();
  });

  tearDown(() => getIt.reset());

  testWidgets('a new medication is registered from the stock screen and shows up in it', (tester) async {
    await tester.pumpWidget(_app(StockPage(viewModel: getIt<StockViewModel>())));
    await tester.pumpAndSettle();

    expect(find.text('Agrega un medicamento con + para llevar la cuenta de sus dosis.'), findsOneWidget);

    await tester.tap(find.byTooltip('Nuevo medicamento'));
    await tester.pumpAndSettle();

    // Nothing is sent while the required fields are missing
    await tester.tap(find.text('Guardar medicamento'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe el nombre del medicamento'), findsOneWidget);
    expect(find.text('Ingresa un número mayor que 0'), findsOneWidget);
    expect(find.text('Ingresa un número entero mayor que 0'), findsOneWidget);
    expect(platform.requests.where((request) => request.method == 'POST'), isEmpty);

    await tester.enterText(_field('Nombre'), 'Metformina');
    await tester.enterText(_field('Dosis por día'), '0,5');
    await tester.enterText(_field('Dosis por envase'), '30');
    await tester.ensureVisible(find.text('Guardar medicamento'));
    await tester.tap(find.text('Guardar medicamento'));
    await tester.pumpAndSettle();

    final post = platform.requests.singleWhere((request) => request.method == 'POST');
    expect(post.url.path, '/api/v1/medication-stocks');
    expect(jsonDecode(post.body), {
      'personUnderCareId': 'elena',
      'medicationName': 'Metformina',
      'dailyConsumption': 0.5,
      'packageSize': 30,
    });
    expect(find.text('Medicamento añadido al stock'), findsOneWidget);
    expect(find.textContaining('Metformina'), findsWidgets);
  });

  testWidgets('a new dose of a medication with stock is linked to it', (tester) async {
    platform.stocks.add({
      'id': 'm7',
      'personUnderCareId': 'elena',
      'medicationName': 'Losartán',
      'dosage': '50 mg',
      'remainingDoses': 20,
      'dailyConsumption': 1,
      'packageSize': 30,
      'lastAcquisitionDate': null,
      'remainingDaysOfSupply': 20,
      'estimatedDepletionDate': null,
      'restockRecommended': false,
    });

    await tester.pumpWidget(_app(MedicationFormPage(viewModel: getIt<MedicationFormViewModel>())));
    await tester.pumpAndSettle();

    // Same medication regardless of case and surrounding spaces
    await tester.enterText(_field('Nombre'), ' losartán ');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byIcon(Icons.layers_outlined), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Las tomas confirmadas se descuentan del stock de Losartán'), findsOneWidget);

    await tester.tap(find.text('Guardar recordatorio'));
    await tester.pumpAndSettle();

    final post = platform.requests.singleWhere((request) => request.method == 'POST');
    expect(post.url.path, '/api/v1/reminders');
    expect(jsonDecode(post.body)['medicationStockId'], 'm7');
  });

  testWidgets('a new dose of a medication without stock is scheduled on its own', (tester) async {
    await tester.pumpWidget(_app(MedicationFormPage(viewModel: getIt<MedicationFormViewModel>())));
    await tester.pumpAndSettle();

    await tester.enterText(_field('Nombre'), 'Paracetamol');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byIcon(Icons.schedule), 200, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('se descuentan del stock'), findsNothing);

    await tester.tap(find.text('Guardar recordatorio'));
    await tester.pumpAndSettle();

    final post = platform.requests.singleWhere((request) => request.method == 'POST');
    expect((jsonDecode(post.body) as Map).containsKey('medicationStockId'), isFalse);
  });
}
