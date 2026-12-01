import 'package:flutter_test/flutter_test.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/subscriptions/application/entitlement_store.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/entitlement_codes.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/subscription.dart';

import '../presentation/my_plan_view_model_test.dart' as fixtures;

class _FailingSubscriptionRepository extends fixtures.FakeSubscriptionRepository {
  @override
  Future<SubscriptionSummary?> getCurrentSubscription(String subscriberId) async {
    throw StateError('Subscriptions unavailable');
  }
}

CareContextStore _signedIn() {
  return CareContextStore()
    ..save(
      const CareContext(
        userAccountId: 'subscriber-1',
        userFullName: 'Ana Torres',
        careRecipientProfileId: 'recipient-1',
        careRecipientName: 'Rosa Torres',
      ),
    );
}

void main() {
  group('EntitlementStore', () {
    test('starts loading and allows nothing until the entitlements arrive', () {
      final store = EntitlementStore(
        repository: fixtures.FakeSubscriptionRepository(),
        careContextStore: _signedIn(),
      );

      expect(store.status, EntitlementStatus.loading);
      expect(store.allows(EntitlementCodes.realTimeLocation), isFalse);
    });

    test('without a subscription the account has the Esencial plan', () async {
      final store = EntitlementStore(
        repository: fixtures.FakeSubscriptionRepository(),
        careContextStore: _signedIn(),
      );

      await store.refresh();

      expect(store.status, EntitlementStatus.loaded);
      expect(store.codes, EntitlementCodes.esencial);
      expect(store.allows(EntitlementCodes.basicReminders), isTrue);
      expect(store.allows(EntitlementCodes.healthMonitoring), isFalse);
    });

    test('a subscription pending payment still counts as Esencial', () async {
      final repository = fixtures.FakeSubscriptionRepository()
        ..summary = fixtures.createSummary(plan: fixtures.premium, status: 'PENDING');
      final store = EntitlementStore(repository: repository, careContextStore: _signedIn());

      await store.refresh();

      expect(store.codes, EntitlementCodes.esencial);
      expect(store.allows(EntitlementCodes.realTimeLocation), isFalse);
    });

    test('an active subscription grants its entitlements', () async {
      final repository = fixtures.FakeSubscriptionRepository()
        ..summary = fixtures.createSummary(plan: fixtures.premium);
      final store = EntitlementStore(repository: repository, careContextStore: _signedIn());

      await store.refresh();

      expect(store.allows(EntitlementCodes.realTimeLocation), isTrue);
      expect(store.allows(EntitlementCodes.healthMonitoring), isTrue);
      expect(store.allows(EntitlementCodes.vitalSignsHistory), isFalse);
    });

    test('fails open when the platform cannot be reached', () async {
      final store = EntitlementStore(
        repository: _FailingSubscriptionRepository(),
        careContextStore: _signedIn(),
      );

      await store.refresh();

      expect(store.status, EntitlementStatus.unavailable);
      expect(store.allows(EntitlementCodes.vitalSignsHistory), isTrue);
    });

    test('takes a summary read by "Mi plan" and forgets it on sign-out', () {
      final store = EntitlementStore(
        repository: fixtures.FakeSubscriptionRepository(),
        careContextStore: _signedIn(),
      );
      var notifications = 0;
      store.addListener(() => notifications++);

      store.update(fixtures.createSummary(plan: fixtures.premium));
      expect(store.allows(EntitlementCodes.geofencing), isTrue);

      // The same entitlements again do not rebuild the gates
      store.update(fixtures.createSummary(plan: fixtures.premium));
      expect(notifications, 1);

      store.clear();
      expect(store.status, EntitlementStatus.loading);
      expect(store.allows(EntitlementCodes.geofencing), isFalse);
    });

    test('names the lowest plan of each gated feature', () {
      expect(EntitlementCodes.minimumPlan(EntitlementCodes.geofencing), PlanTier.guardianPlus);
      expect(EntitlementCodes.minimumPlan(EntitlementCodes.locationHistory), PlanTier.cuidadoPro);
      expect(EntitlementCodes.minimumPlan(EntitlementCodes.emergencyAlerts), PlanTier.esencial);
    });
  });
}
