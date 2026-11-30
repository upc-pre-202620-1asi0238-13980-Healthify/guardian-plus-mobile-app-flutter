import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/activity/activity_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/activity/activity_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/appointment_form/appointment_form_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/appointment_form/appointment_form_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/appointments/appointments_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/appointments/appointments_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/hydration/hydration_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/hydration/hydration_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/inactivity/inactivity_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/inactivity/inactivity_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication/medication_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication/medication_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication_form/medication_form_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication_form/medication_form_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routine_category.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/sleep/sleep_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/sleep/sleep_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/stock/stock_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/stock/stock_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/stock_form/stock_form_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/stock_form/stock_form_view_model.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/entitlement_codes.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/plan_gate/plan_gate.dart';

// Screens of Care Routines & Wellness. Each one gets a fresh view model (registerFactory) and disposes it.

/// Opens the screen of one routine from the routines tab; completes when the user comes back.
Future<void> openRoutineCategory(BuildContext context, RoutineCategory category) {
  Widget page(BuildContext context) => switch (category) {
    RoutineCategory.medication => MedicationPage(viewModel: getIt<MedicationViewModel>()),
    RoutineCategory.appointments => AppointmentsPage(viewModel: getIt<AppointmentsViewModel>()),
    RoutineCategory.activity => ActivityPage(viewModel: getIt<ActivityViewModel>()),
    RoutineCategory.hydration => HydrationPage(viewModel: getIt<HydrationViewModel>()),
    RoutineCategory.sleep => SleepPage(viewModel: getIt<SleepViewModel>()),
    RoutineCategory.inactivity => InactivityPage(viewModel: getIt<InactivityViewModel>()),
    RoutineCategory.stock => StockPage(viewModel: getIt<StockViewModel>()),
  };
  final entitlement = _entitlementOf(category);

  return Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (context) =>
          entitlement == null ? page(context) : PlanGate.builder(entitlement: entitlement, builder: page),
    ),
  );
}

// Medication and appointment reminders are in every plan (BASIC_REMINDERS)
String? _entitlementOf(RoutineCategory category) => switch (category) {
  RoutineCategory.medication || RoutineCategory.appointments => null,
  RoutineCategory.stock => EntitlementCodes.treatmentAdherence,
  RoutineCategory.activity ||
  RoutineCategory.hydration ||
  RoutineCategory.sleep ||
  RoutineCategory.inactivity => EntitlementCodes.sleepActivityMonitoring,
};

/// "Nueva toma". A form goes back to the list below it with the confirmation to show, or null if cancelled.
Future<RoutineMessage?> openMedicationForm(BuildContext context) {
  return Navigator.push<RoutineMessage>(
    context,
    MaterialPageRoute(builder: (context) => MedicationFormPage(viewModel: getIt<MedicationFormViewModel>())),
  );
}

/// "Nuevo medicamento" of the stock, with the confirmation to show, or null if cancelled.
Future<RoutineMessage?> openStockForm(BuildContext context) {
  return Navigator.push<RoutineMessage>(
    context,
    MaterialPageRoute(builder: (context) => StockFormPage(viewModel: getIt<StockFormViewModel>())),
  );
}

/// "Nueva cita", with the confirmation to show, or null if cancelled.
Future<RoutineMessage?> openAppointmentForm(BuildContext context) {
  return Navigator.push<RoutineMessage>(
    context,
    MaterialPageRoute(builder: (context) => AppointmentFormPage(viewModel: getIt<AppointmentFormViewModel>())),
  );
}
