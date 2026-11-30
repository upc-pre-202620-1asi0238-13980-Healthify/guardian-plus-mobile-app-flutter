import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/auth/application/logout_use_case.dart';
import 'package:guardian_plus_app/features/auth/presentation/login_page.dart';
import 'package:guardian_plus_app/features/auth/presentation/login_viewmodel.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routines_page.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routines_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/upcoming/upcoming_routines_view_model.dart';
import 'package:guardian_plus_app/features/emergency_alerting/presentation/active_alerts/active_alerts_view_model.dart';
import 'package:guardian_plus_app/features/emergency_alerting/presentation/alert_history/alert_history_view_model.dart';
import 'package:guardian_plus_app/features/emergency_alerting/presentation/alerts/alerts_page.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/health/health_page.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/home_page.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/live_vitals/live_vitals_view_model.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/vital_history/vital_history_view_model.dart';
import 'package:guardian_plus_app/features/main/guardian_bottom_bar.dart';
import 'package:guardian_plus_app/features/main/top_level_destination.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/perimeter/perimeter_monitoring_page.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/perimeter/perimeter_monitoring_view_model.dart';
import 'package:guardian_plus_app/features/profile/presentation/navigation/profile_navigation.dart';
import 'package:guardian_plus_app/features/subscriptions/application/entitlement_store.dart';

/// App shell behind the sign-in: one tab per bounded context, starting on "Inicio". The pages follow the
/// order of [TopLevelDestination].
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with WidgetsBindingObserver {
  TopLevelDestination _selected = TopLevelDestination.home;

  // The care context is loaded by now, so the plan gates can learn the plan
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    getIt<EntitlementStore>().refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // A plan paid or changed elsewhere (e.g. the web) shows up when coming back
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) getIt<EntitlementStore>().refresh();
  }

  void _open(TopLevelDestination tab) => setState(() => _selected = tab);

  // Back to the login with nothing left behind: the tabs and their view models go with this page
  void _logout() {
    getIt<LogoutUseCase>().execute();
    getIt<EntitlementStore>().clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => LoginPage(viewModel: getIt<LoginViewmodel>()),
      ),
      (route) => false,
    );
  }

  // Created once: each page owns its view model and disposes it, so the tabs must not be rebuilt on every switch
  late final List<Widget> _pages = [
    HomePage(
      viewModel: getIt<LiveVitalsViewModel>(),
      upcomingViewModel: getIt<UpcomingRoutinesViewModel>(),
      onSeeVitalsTap: () => _open(TopLevelDestination.health),
      onSeeScheduleTap: () => _open(TopLevelDestination.routines),
      onAlertsTap: () => _open(TopLevelDestination.alerts),
      onLogout: _logout,
      onProfileTap: () => openProfile(context, onLogout: _logout),
    ),
    HealthPage(
      liveVitalsViewModel: getIt<LiveVitalsViewModel>(),
      vitalHistoryViewModel: getIt<VitalHistoryViewModel>(),
    ),
    AlertsPage(
      activeAlertsViewModel: getIt<ActiveAlertsViewModel>(),
      alertHistoryViewModel: getIt<AlertHistoryViewModel>(),
    ),
    RoutinesPage(viewModel: getIt<RoutinesViewModel>()),
    PerimeterMonitoringPage(viewModel: getIt<PerimeterMonitoringViewModel>()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keeps every tab alive, with its scroll position and loaded data
      body: IndexedStack(index: _selected.index, children: _pages),
      bottomNavigationBar: GuardianBottomBar(
        selected: _selected,
        onDestinationTap: _open,
      ),
    );
  }
}
