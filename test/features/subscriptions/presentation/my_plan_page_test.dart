import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/my_plan/my_plan_page.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/my_plan/my_plan_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'my_plan_view_model_test.dart'
    show
        FakeStripePaymentService,
        FakeSubscriptionRepository,
        basic,
        createSummary,
        premium,
        pro;

void main() {
  late FakeSubscriptionRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = FakeSubscriptionRepository()
      ..plans = [basic, premium, pro]
      ..summary = createSummary(plan: premium);
  });

  Future<void> openPlans(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 12000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: GuardianTheme.light(),
        home: MyPlanPage(
          viewModel: MyPlanViewModel(
            repository: repository,
            subscriberId: 'subscriber-1',
            paymentService: FakeStripePaymentService(),
          ),
          onBack: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers to upgrade or to switch when the period ends', (
    tester,
  ) async {
    await openPlans(tester);

    expect(find.text('Plan actual'), findsOneWidget);
    expect(find.text('Mejorar a este plan'), findsOneWidget);
    expect(find.text('Cambiar al terminar el período'), findsOneWidget);
  });

  testWidgets('a downgrade keeps the plan until the period ends', (
    tester,
  ) async {
    await openPlans(tester);

    await tester.tap(find.text('Cambiar al terminar el período'));
    await tester.pumpAndSettle();
    expect(find.text('Cambiar de plan'), findsOneWidget);
    expect(
      find.textContaining('Sigues con Guardian Premium hasta el'),
      findsOneWidget,
    );

    await tester.tap(find.text('Programar cambio'));
    await tester.pumpAndSettle();

    expect(repository.changePlanRequests, 1);
    expect(
      find.text('Listo: el cambio se aplicará al terminar tu período actual.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Tu plan cambiará a Guardian Basic el'),
      findsOneWidget,
    );
    expect(find.text('Cambio programado'), findsOneWidget);

    await tester.tap(find.text('Mantener mi plan actual'));
    await tester.pumpAndSettle();

    expect(find.text('Mantendrás tu plan actual.'), findsOneWidget);
    expect(find.text('Cambiar al terminar el período'), findsOneWidget);
  });

  testWidgets('an upgrade shows what is paid today', (tester) async {
    await openPlans(tester);

    await tester.tap(find.text('Mejorar a este plan'));
    await tester.pumpAndSettle();

    expect(find.text('Mejorar plan'), findsOneWidget);
    expect(find.textContaining(' hoy'), findsOneWidget);
    expect(
      find.textContaining('Tu renovación sigue siendo el'),
      findsOneWidget,
    );
  });
}
