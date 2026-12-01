import 'package:guardian_plus_app/features/subscriptions/domain/subscription.dart';

abstract interface class SubscriptionRepository {
  Future<List<SubscriptionPlan>> getPlans();

  Future<SubscriptionSummary?> getCurrentSubscription(String subscriberId);

  Future<Subscription> requestSubscription({
    required String subscriberId,
    required String planId,
  });

  Future<PaymentInitiation> initiateActivationPayment(String subscriptionId);

  Future<PaymentInitiation> initiateRenewalPayment(String subscriptionId);

  /// Pays the difference to move to a more expensive plan; the plan changes
  /// once the payment is confirmed.
  Future<PaymentInitiation> initiatePlanChangePayment({
    required String subscriptionId,
    required String newPlanId,
  });

  /// Schedules a cheaper plan for the end of the current period.
  Future<Subscription> changePlan({
    required String subscriptionId,
    required String newPlanId,
  });

  /// Keeps the current plan instead of the scheduled downgrade.
  Future<Subscription> cancelScheduledPlanChange(String subscriptionId);

  Future<Subscription> requestCancellation(String subscriptionId);
}
