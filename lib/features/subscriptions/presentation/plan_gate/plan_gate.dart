import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/subscriptions/application/entitlement_store.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/entitlement_codes.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/navigation/subscriptions_navigation.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

/// Shows a screen only when the plan of the account includes [entitlement];
/// otherwise a [PlanLockedView] that leads to "Mi plan".
///
/// Use [PlanGate.builder] for screens that own (and dispose) their view model:
/// the screen is built once, and only when it is allowed.
class PlanGate extends StatefulWidget {
  final String entitlement;
  final Widget? child;
  final WidgetBuilder? builder;

  /// Defaults to the app's [EntitlementStore].
  final EntitlementStore? store;

  /// Defaults to opening "Mi plan".
  final VoidCallback? onUpgrade;

  const PlanGate({
    super.key,
    required this.entitlement,
    required Widget this.child,
    this.store,
    this.onUpgrade,
  }) : builder = null;

  const PlanGate.builder({
    super.key,
    required this.entitlement,
    required WidgetBuilder this.builder,
    this.store,
    this.onUpgrade,
  }) : child = null;

  @override
  State<PlanGate> createState() => _PlanGateState();
}

class _PlanGateState extends State<PlanGate> {
  late final EntitlementStore _store =
      widget.store ?? getIt<EntitlementStore>();

  // The screen of [PlanGate.builder], built once while allowed so its view
  // model is created once
  Widget? _built;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        if (_store.isLoading) {
          _built = null;
          // A Scaffold, so a pushed route is not left without a background
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!_store.allows(widget.entitlement)) {
          _built = null;
          return PlanLockedView(
            minimumPlan: EntitlementCodes.minimumPlan(widget.entitlement),
            onUpgrade: widget.onUpgrade ?? () => openMyPlan(context),
          );
        }
        return widget.child ?? (_built ??= widget.builder!(context));
      },
    );
  }
}

/// Shows [child] only when the plan includes [entitlement], and nothing
/// otherwise: for sections inside a screen that stays open.
class PlanVisibility extends StatelessWidget {
  final String entitlement;
  final Widget child;
  final EntitlementStore? store;

  const PlanVisibility({
    super.key,
    required this.entitlement,
    required this.child,
    this.store,
  });

  @override
  Widget build(BuildContext context) {
    final store = this.store ?? getIt<EntitlementStore>();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) =>
          store.allows(entitlement) ? child : const SizedBox.shrink(),
    );
  }
}

/// "Función no incluida en tu plan", the lowest plan that has it and
/// "Mejorar plan". Pushed screens keep a back button.
class PlanLockedView extends StatelessWidget {
  final PlanTier minimumPlan;
  final VoidCallback onUpgrade;

  const PlanLockedView({
    super.key,
    required this.minimumPlan,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final availability = minimumPlan == PlanTier.cuidadoPro
        ? l10n.planGateAvailableInCuidadoPro
        : l10n.planGateAvailableFromGuardianPlus;

    return Scaffold(
      appBar: canPop ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.lock_outline,
                    size: 28,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.planGateLockedTitle,
                  textAlign: TextAlign.center,
                  style: text.titleMedium?.copyWith(color: colors.onSurface),
                ),
                const SizedBox(height: 8),
                Text(
                  availability,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: onUpgrade,
                  child: Text(l10n.planGateUpgrade),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
