import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/my_plan/my_plan_page.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/my_plan/my_plan_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'my_plan_view_model_test.dart' as fixtures;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> verifyMobileLayout(
    WidgetTester tester, {
    required Size size,
    double textScale = 1.0,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = fixtures.FakeSubscriptionRepository();

    final paymentService = fixtures.FakeStripePaymentService();

    final viewModel = MyPlanViewModel(
      repository: repository,
      subscriberId: 'subscriber-1',
      paymentService: paymentService,
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: GuardianTheme.light(highContrast: false, reduceMotion: false),
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: MyPlanPage(viewModel: viewModel, onBack: () {}),
      ),
    );

    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    expect(find.text('Guardian Basic'), findsOneWidget);

    final premiumPlan = find.text('Guardian Premium');

    await tester.scrollUntilVisible(
      premiumPlan,
      180,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.pumpAndSettle();

    expect(premiumPlan, findsOneWidget);

    expect(find.text('Contratar plan'), findsWidgets);

    expect(tester.takeException(), isNull);

    // Rendering must not initiate subscriptions or payments.
    expect(repository.subscriptionRequests, 0);
    expect(repository.activationRequests, 0);
    expect(paymentService.presentations, 0);

    await tester.pumpWidget(const SizedBox.shrink());

    await tester.pumpAndSettle();
  }

  group('My Plan mobile layout', () {
    testWidgets('renders on a compact mobile screen', (tester) async {
      await verifyMobileLayout(tester, size: const Size(320, 640));
    });

    testWidgets('renders with accessibility text scaling', (tester) async {
      await verifyMobileLayout(
        tester,
        size: const Size(360, 800),
        textScale: 1.15,
      );
    });

    testWidgets('renders on a large mobile screen', (tester) async {
      await verifyMobileLayout(tester, size: const Size(412, 915));
    });
  });

  group('Plan changes', () {
    late fixtures.FakeSubscriptionRepository repository;

    setUp(() {
      repository = fixtures.FakeSubscriptionRepository()
        ..plans = [fixtures.basic, fixtures.premium, fixtures.pro]
        ..summary = fixtures.createSummary(plan: fixtures.premium);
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
              paymentService: fixtures.FakeStripePaymentService(),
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
        find.text(
          'Listo: el cambio se aplicará al terminar tu período actual.',
        ),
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
  });
}
