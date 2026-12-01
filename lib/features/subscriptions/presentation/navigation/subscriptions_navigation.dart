import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/subscriptions/application/entitlement_store.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/subscription_repository.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/my_plan/my_plan_page.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/my_plan/my_plan_view_model.dart';

/// "Mi plan" of the signed-in account; completes when the user comes back.
Future<void> openMyPlan(BuildContext context) {
  final subscriberId = getIt<CareContextStore>().require().userAccountId;

  final viewModel = MyPlanViewModel(
    repository: getIt<SubscriptionRepository>(),
    subscriberId: subscriberId,
    onSummaryRead: getIt<EntitlementStore>().update,
  );

  return Navigator.push<void>(
    context,
    MaterialPageRoute<void>(
      builder: (pageContext) => MyPlanPage(
        viewModel: viewModel,
        onBack: () => Navigator.pop(pageContext),
      ),
    ),
  );
}
