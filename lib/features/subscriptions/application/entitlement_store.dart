import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/entitlement_codes.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/subscription.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/subscription_repository.dart';

enum EntitlementStatus { loading, loaded, unavailable }

/// The entitlements of the signed-in account, which decide what the plan gates
/// show. Without a subscription (or with one still pending payment) the
/// account has the Esencial plan. When the platform cannot be reached the
/// store is "unavailable" and fails open: every feature is allowed.
class EntitlementStore extends ChangeNotifier {
  final SubscriptionRepository repository;
  final CareContextStore careContextStore;

  EntitlementStore({required this.repository, required this.careContextStore});

  EntitlementStatus _status = EntitlementStatus.loading;
  Set<String> _codes = const {};

  // Discards answers of a refresh that was superseded or cleared meanwhile
  int _generation = 0;

  EntitlementStatus get status => _status;

  Set<String> get codes => _codes;

  bool get isLoading => _status == EntitlementStatus.loading;

  /// Whether a feature behind [code] can be shown. False while loading.
  bool allows(String code) => switch (_status) {
    EntitlementStatus.loading => false,
    EntitlementStatus.loaded => _codes.contains(code),
    EntitlementStatus.unavailable => true,
  };

  /// Reloads the entitlements of the account in the care context.
  Future<void> refresh() async {
    final careContext = careContextStore.current;
    final generation = ++_generation;

    if (careContext == null) {
      _set(EntitlementStatus.unavailable, const {});
      return;
    }

    try {
      final summary = await repository.getCurrentSubscription(
        careContext.userAccountId,
      );
      if (generation != _generation) return;
      _apply(summary);
    } catch (_) {
      if (generation != _generation) return;
      _set(EntitlementStatus.unavailable, const {});
    }
  }

  /// Takes a subscription already read elsewhere, e.g. by "Mi plan" after a
  /// payment or a plan change, without another request.
  void update(SubscriptionSummary? summary) {
    _generation++;
    _apply(summary);
  }

  /// Forgets the entitlements on sign-out.
  void clear() {
    _generation++;
    _set(EntitlementStatus.loading, const {});
  }

  void _apply(SubscriptionSummary? summary) {
    final granted = summary == null || summary.subscription.isPending
        ? const <String>{}
        : summary.entitlements.map((entitlement) => entitlement.code);

    _set(EntitlementStatus.loaded, {...EntitlementCodes.esencial, ...granted});
  }

  void _set(EntitlementStatus status, Set<String> codes) {
    if (status == _status && setEquals(codes, _codes)) return;
    _status = status;
    _codes = Set.unmodifiable(codes);
    notifyListeners();
  }
}
