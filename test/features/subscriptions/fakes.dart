import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/subscriptions/application/entitlement_store.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/subscription.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/subscription_repository.dart';

/// In-memory test doubles. The values here exist only in tests.

class _UnusedSubscriptionRepository implements SubscriptionRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// An [EntitlementStore] for the screens behind the plan gates. Without
/// [codes] it is "unavailable", so every gate is open; with them, the account
/// has an active subscription granting those codes.
EntitlementStore fakeEntitlementStore({Set<String>? codes}) {
  final store = EntitlementStore(
    repository: _UnusedSubscriptionRepository(),
    careContextStore: CareContextStore(),
  );

  if (codes == null) {
    // Without a care context the store fails open right away
    store.refresh();
    return store;
  }

  final now = DateTime.utc(2026, 11, 30);
  store.update(
    SubscriptionSummary(
      subscription: Subscription(
        id: 'subscription-test',
        subscriberId: 'user-test',
        planId: 'plan-test',
        status: 'ACTIVE',
        currentPeriodStart: now,
        currentPeriodEnd: now.add(const Duration(days: 30)),
        cancelAtPeriodEnd: false,
        createdAt: now,
        updatedAt: now,
      ),
      entitlements: [
        for (final code in codes) Entitlement(code: code, name: code, description: ''),
      ],
    ),
  );
  return store;
}
