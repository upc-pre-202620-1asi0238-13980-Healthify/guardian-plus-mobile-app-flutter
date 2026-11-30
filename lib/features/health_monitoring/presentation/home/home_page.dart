import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/auth/presentation/logout_dialog.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_labels.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/navigation/care_routines_wellness_navigation.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routine_category.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/upcoming/upcoming_routines_view_model.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/error_state.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/common/live_vitals_state.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/components/care_recipient_card.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/components/home_header.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/components/quick_actions_row.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/components/section_title.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/components/status_hero_card.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/components/upcoming_card.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/home/components/vitals_summary_card.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/live_vitals/live_vitals_view_model.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/wearable/link_wearable_sheet.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/wearable/link_wearable_view_model.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/wearable/wearable_details_page.dart';
import 'package:guardian_plus_app/features/health_monitoring/presentation/wearable/wearable_details_view_model.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/domain/communication.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/call/call_page.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/call/call_view_model.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/perimeter/perimeter_monitoring_page.dart';
import 'package:guardian_plus_app/features/mobility_geofencing/presentation/perimeter/perimeter_monitoring_view_model.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

/// "Inicio" tab: how the care recipient is doing right now. Only reads live vitals, so no view model of its own.
class HomePage extends StatefulWidget {
  final Future<void> Function()? onProfileTap;
  final LiveVitalsViewModel viewModel;
  // "Lo próximo" comes from Care Routines & Wellness
  final UpcomingRoutinesViewModel upcomingViewModel;
  final VoidCallback onSeeVitalsTap;
  // "Ver agenda" opens the routines tab of the shell
  final VoidCallback onSeeScheduleTap;
  final VoidCallback onAlertsTap;
  // Signing out belongs to the shell, which goes back to the login
  final VoidCallback onLogout;

  const new({
    super.key,
    this.onProfileTap,
    required this.viewModel,
    required this.upcomingViewModel,
    required this.onSeeVitalsTap,
    required this.onSeeScheduleTap,
    required this.onAlertsTap,
    required this.onLogout,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final LiveVitalsViewModel _viewModel = widget.viewModel;
  late final UpcomingRoutinesViewModel _upcomingViewModel = widget.upcomingViewModel;

  @override
  void dispose() {
    // The page owns its view models (registerFactory)
    _viewModel.dispose();
    _upcomingViewModel.dispose();
    super.dispose();
  }

  // A dose confirmed or a routine scheduled there shows up here when coming back
  Future<void> _openRoutine(RoutineCategory category) async {
    await openRoutineCategory(context, category);
    if (mounted) _upcomingViewModel.load();
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Próximamente')));
  }

  Future<void> _linkWristband() async {
    final linked = await showLinkWearableSheet(
      context,
      viewModel: getIt<LinkWearableViewModel>(),
      careRecipientFirstName: _viewModel.careContext.careRecipientFirstName,
    );
    if (!linked || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dispositivo vinculado')));
    _viewModel.load();
  }

  // The Kotlin app signs out from its Profile menu, which this app does not have yet, so the avatar asks directly
  Future<void> _openAccount() async {
    if (widget.onProfileTap != null) {
      await widget.onProfileTap!();
      return;
    }

    await _confirmLogout();
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showLogoutDialog(
      context,
      careRecipientFirstName: _viewModel.careContext.careRecipientFirstName,
    );
    if (confirmed) widget.onLogout();
  }

  // A wristband linked or replaced there shows up here when coming back
  Future<void> _openWristband() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => WearableDetailsPage(viewModel: getIt<WearableDetailsViewModel>()),
      ),
    );
    if (mounted) _viewModel.load();
  }

  // Direct communication (US-23): video first, the platform degrades it to voice or reports what the wearable lacks
  Future<void> _openVideoCall() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => CallPage(viewModel: getIt<CallViewModel>(param1: CallType.video)),
      ),
    );
    if (mounted) _viewModel.load();
  }

  // Location and safe zones (US-18, EP04)
  Future<void> _openLocation() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => PerimeterMonitoringPage(viewModel: getIt<PerimeterMonitoringViewModel>()),
      ),
    );
    if (mounted) _viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, child) {
            final state = _viewModel.state;
            return switch (state) {
              // Old readings stay visible during refreshes; the spinner is only for the very first load
              LiveVitalsState(vitals: null, isLoading: true) => const Center(child: CircularProgressIndicator()),
              LiveVitalsState(vitals: null) => ErrorState(
                message: state.errorMessage ?? 'La pulsera aún no envió lecturas',
                onRetry: _viewModel.load,
              ),
              _ => _HomeContent(
                viewModel: _viewModel,
                upcomingViewModel: _upcomingViewModel,
                onBellTap: widget.onAlertsTap,
                onAvatarTap: _openAccount,
                onSeeVitalsTap: widget.onSeeVitalsTap,
                onSeeScheduleTap: widget.onSeeScheduleTap,
                onRoutineTap: _openRoutine,
                onComingSoon: _showComingSoon,
                onLinkWristbandTap: _linkWristband,
                onWristbandTap: _openWristband,
                onVideoTap: _openVideoCall,
                onLocationTap: _openLocation,
              ),
            };
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final LiveVitalsViewModel viewModel;
  final UpcomingRoutinesViewModel upcomingViewModel;
  final VoidCallback onBellTap;
  final VoidCallback onAvatarTap;
  final VoidCallback onSeeVitalsTap;
  final VoidCallback onSeeScheduleTap;
  final ValueChanged<RoutineCategory> onRoutineTap;
  final VoidCallback onComingSoon;
  final VoidCallback onLinkWristbandTap;
  final VoidCallback onWristbandTap;
  final VoidCallback onVideoTap;
  final VoidCallback onLocationTap;

  const new({
    required this.viewModel,
    required this.upcomingViewModel,
    required this.onBellTap,
    required this.onAvatarTap,
    required this.onSeeVitalsTap,
    required this.onSeeScheduleTap,
    required this.onRoutineTap,
    required this.onComingSoon,
    required this.onLinkWristbandTap,
    required this.onWristbandTap,
    required this.onVideoTap,
    required this.onLocationTap,
  });

  @override
  Widget build(BuildContext context) {
    final state = viewModel.state;
    final careContext = viewModel.careContext;
    final vitals = state.vitals!;
    const gap = SizedBox(height: 16);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        HomeHeader(
          userInitials: viewModel.userInitials,
          userFirstName: careContext.userFirstName,
          careRecipientFirstName: state.careRecipientFirstName,
          allWithinRange: state.allWithinRange,
          hour: state.now.toLocal().hour,
          onBellTap: onBellTap,
          onAvatarTap: onAvatarTap,
        ),
        gap,
        CareRecipientCard(
          name: careContext.careRecipientName,
          hasLiveSignal: state.hasLiveSignal,
          onChangeTap: onComingSoon,
        ),
        gap,
        StatusHeroCard(
          careRecipientFirstName: state.careRecipientFirstName,
          allWithinRange: state.allWithinRange,
          hasLiveSignal: state.hasLiveSignal,
          updatedText: relativeTime(context.l10n, vitals.retrievedAt, state.now),
          hasWristband: state.hasWristband,
          onLinkWristbandTap: onLinkWristbandTap,
          onWristbandTap: onWristbandTap,
        ),
        gap,
        // Calling by phone is still pending; video and location open the mobility_geofencing screens
        QuickActionsRow(onCallTap: onComingSoon, onVideoTap: onVideoTap, onLocationTap: onLocationTap),
        gap,
        SectionTitle(title: 'Signos vitales', action: 'Ver detalle', onActionTap: onSeeVitalsTap),
        gap,
        VitalsSummaryCard(
          vitals: vitals,
          bloodPressureText: state.bloodPressureText,
          bloodPressureOutOfRange: state.bloodPressureOutOfRange,
          now: state.now,
        ),
        gap,
        SectionTitle(
          title: context.l10n.homeUpcomingTitle,
          action: context.l10n.homeSeeSchedule,
          onActionTap: onSeeScheduleTap,
        ),
        gap,
        ListenableBuilder(
          listenable: upcomingViewModel,
          builder: (context, child) {
            final upcoming = upcomingViewModel.state;
            // Hidden until the first day arrives, so the home never shows a made-up routine
            if (!upcoming.isLoaded) return const SizedBox.shrink();
            final next = upcoming.nextReminder;
            return UpcomingCard(
              next: next,
              today: upcoming.today,
              now: upcoming.now,
              onNextTap: () {
                if (next != null) onRoutineTap(RoutineCategory.of(next.type));
              },
            );
          },
        ),
      ],
    );
  }
}
