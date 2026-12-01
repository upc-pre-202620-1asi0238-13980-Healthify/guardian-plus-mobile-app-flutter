import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/subscriptions/application/entitlement_store.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/entitlement_codes.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/plan_gate/plan_gate.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';

import 'my_plan_view_model_test.dart' as fixtures;

EntitlementStore _store() {
  return EntitlementStore(
    repository: fixtures.FakeSubscriptionRepository(),
    careContextStore: CareContextStore(),
  );
}

Widget _app(Widget home) {
  return MaterialApp(
    locale: const Locale('es'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: GuardianTheme.light(highContrast: false, reduceMotion: false),
    home: home,
  );
}

void main() {
  testWidgets('shows a loader while the entitlements load', (tester) async {
    await tester.pumpWidget(
      _app(
        PlanGate(
          entitlement: EntitlementCodes.geofencing,
          store: _store(),
          child: const Text('Zonas seguras'),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Zonas seguras'), findsNothing);
  });

  testWidgets('locks a feature outside the plan and offers the upgrade', (tester) async {
    final store = _store()..update(null);
    var upgrades = 0;

    await tester.pumpWidget(
      _app(
        PlanGate(
          entitlement: EntitlementCodes.locationHistory,
          store: store,
          onUpgrade: () => upgrades++,
          child: const Text('Historial'),
        ),
      ),
    );

    expect(find.text('Historial'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.text('Función no incluida en tu plan'), findsOneWidget);
    expect(find.text('Disponible en Cuidado Pro'), findsOneWidget);

    await tester.tap(find.text('Mejorar plan'));
    expect(upgrades, 1);
  });

  testWidgets('opens once the plan includes the feature', (tester) async {
    final store = _store()..update(null);
    var builds = 0;

    await tester.pumpWidget(
      _app(
        PlanGate.builder(
          entitlement: EntitlementCodes.realTimeLocation,
          store: store,
          onUpgrade: () {},
          builder: (_) {
            builds++;
            return const Text('Ubicación');
          },
        ),
      ),
    );

    expect(find.text('Disponible desde Guardian+'), findsOneWidget);

    store.update(fixtures.createSummary(plan: fixtures.premium));
    await tester.pump();

    expect(find.text('Ubicación'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNothing);

    // Refreshes and rebuilds keep the screen (and its view model) built once
    await store.refresh();
    await tester.pump();
    expect(builds, 1);
  });

  testWidgets('hides sections outside the plan', (tester) async {
    final store = _store()..update(null);

    await tester.pumpWidget(
      _app(
        PlanVisibility(
          entitlement: EntitlementCodes.treatmentAdherence,
          store: store,
          child: const Text('Adherencia'),
        ),
      ),
    );

    expect(find.text('Adherencia'), findsNothing);
  });
}
