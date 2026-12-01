import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/perimeter/perimeter_monitoring_page.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/perimeter/perimeter_monitoring_view_model.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/entitlement_codes.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/plan_gate/plan_gate.dart';

/// "Ubicación" (US-18, EP04): the live position and safe zones of the person under care, for the plans with
/// real-time location. Every entry point (tab, home, alert, call) goes through here.
Widget perimeterMonitoringScreen() {
  return PlanGate.builder(
    entitlement: EntitlementCodes.realTimeLocation,
    builder: (_) => PerimeterMonitoringPage(viewModel: getIt<PerimeterMonitoringViewModel>()),
  );
}

/// Opens [perimeterMonitoringScreen]; completes when the user comes back.
Future<void> openPerimeterMonitoring(BuildContext context) {
  return Navigator.push<void>(
    context,
    MaterialPageRoute<void>(builder: (_) => perimeterMonitoringScreen()),
  );
}
