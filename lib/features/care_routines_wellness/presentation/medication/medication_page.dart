import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/adherence.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/care_routine_policies.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder_status.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_banner.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_delete_dialog.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_card.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_labels.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_progress_bar.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_screen_states.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_timeline_item.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_tone.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_top_bar.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication/medication_state.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication/medication_view_model.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/navigation/care_routines_wellness_navigation.dart';
import 'package:guardian_plus_app/features/subscriptions/domain/entitlement_codes.dart';
import 'package:guardian_plus_app/features/subscriptions/presentation/plan_gate/plan_gate.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

class MedicationPage extends StatefulWidget {
  final MedicationViewModel viewModel;

  const new({super.key, required this.viewModel});

  @override
  State<MedicationPage> createState() => _MedicationPageState();
}

class _MedicationPageState extends State<MedicationPage> {
  late final MedicationViewModel _viewModel = widget.viewModel;

  @override
  void dispose() {
    // The page owns its view model: every visit starts with a fresh one (registerFactory)
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openForm() async {
    final message = await openMedicationForm(context);
    if (message != null) _viewModel.onFormResult(message);
  }

  // Marking a dose as missed closes it for good, so it is asked first
  Future<void> _reviewDose(Reminder dose) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.medicationMissDialogTitle(dose.displayTitle(l10n))),
        content: Text(l10n.medicationMissDialogMessage(_viewModel.careRecipientFirstName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.medicationMissDialogConfirm)),
        ],
      ),
    );
    if (confirmed == true) _viewModel.markDoseAsMissed(dose);
  }

  Future<void> _deleteDose(Reminder dose) async {
    if (await confirmReminderDeletion(context, dose.displayTitle(context.l10n))) _viewModel.deleteDose(dose);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: RoutineTopBar(
        title: l10n.routineMedicationTitle,
        subtitle: l10n.medicationSubtitle,
        onBackPressed: () => Navigator.pop(context),
        action: RoutineTopBarButton(icon: Icons.add, tooltip: l10n.medicationNewDose, onPressed: _openForm),
      ),
      body: RoutineMessageEffect(
        source: _viewModel,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, child) {
            final state = _viewModel.state;
            return switch (state) {
              MedicationState(isLoaded: false, errorMessage: null) => const RoutineLoadingState(),
              MedicationState(isLoaded: false) => RoutineErrorState(
                message: state.errorMessage,
                onRetry: _viewModel.load,
              ),
              _ => _MedicationList(
                state: state,
                careRecipientFirstName: _viewModel.careRecipientFirstName,
                onAddDose: _openForm,
                onConfirmDose: _viewModel.confirmDose,
                onReviewDose: _reviewDose,
                onDeleteDose: _deleteDose,
              ),
            };
          },
        ),
      ),
    );
  }
}

class _MedicationList extends StatelessWidget {
  final MedicationState state;
  final String careRecipientFirstName;
  final VoidCallback onAddDose;
  final ValueChanged<Reminder> onConfirmDose;
  final ValueChanged<Reminder> onReviewDose;
  final ValueChanged<Reminder> onDeleteDose;

  const new({
    required this.state,
    required this.careRecipientFirstName,
    required this.onAddDose,
    required this.onConfirmDose,
    required this.onReviewDose,
    required this.onDeleteDose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final doses = state.doses;
    final nextDose = state.nextDose;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        if (nextDose != null) ...[
          _NextDoseBanner(dose: nextDose, now: state.now, careRecipientFirstName: careRecipientFirstName),
          const SizedBox(height: 10),
        ],
        RoutineSectionTitle(
          text: l10n.medicationToday,
          trailing: doses.isEmpty
              ? null
              : RoutineBadge(text: l10n.medicationTakenOfTotal(state.takenCount, doses.length)),
        ),
        if (doses.isEmpty)
          RoutineEmptyState(
            icon: Icons.medication_outlined,
            title: l10n.medicationEmptyTitle,
            message: l10n.medicationEmptyMessage,
            actionLabel: l10n.medicationNewDose,
            onAction: onAddDose,
          ),
        for (final dose in doses) ...[
          const SizedBox(height: 10),
          _DoseItem(
            key: ValueKey(dose.id),
            dose: dose,
            isNext: dose.id == nextDose?.id,
            isBusy: state.busyReminderId == dose.id,
            onConfirm: () => onConfirmDose(dose),
            onDelete: () => onDeleteDose(dose),
          ),
        ],
        for (final dose in state.unconfirmedDoses) ...[
          const SizedBox(height: 10),
          RoutineBanner(
            key: ValueKey('review-${dose.id}'),
            icon: Icons.warning_amber_rounded,
            title: l10n.medicationUnconfirmedTitle(dose.displayTitle(l10n)),
            message: l10n.medicationUnconfirmedMessage(CareRoutinePolicies.reminderReissueTolerance.inMinutes),
            tone: RoutineTone.orange,
            actionLabel: l10n.medicationReview,
            isActionLoading: state.busyReminderId == dose.id,
            onAction: () => onReviewDose(dose),
          ),
        ],
        // The reminders are in every plan; their adherence only in the plans with treatment adherence
        PlanVisibility(
          entitlement: EntitlementCodes.treatmentAdherence,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              RoutineSectionTitle(text: l10n.medicationWeeklyAdherence),
              const SizedBox(height: 10),
              _WeeklyAdherenceCard(adherence: state.weeklyAdherence),
            ],
          ),
        ),
      ],
    );
  }
}

class _NextDoseBanner extends StatelessWidget {
  final Reminder dose;
  final DateTime now;
  final String careRecipientFirstName;

  const new({required this.dose, required this.now, required this.careRecipientFirstName});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final issued = dose.status != ReminderStatus.scheduled;
    return RoutineBanner(
      icon: Icons.notifications_none,
      title: issued
          ? l10n.medicationTimeFor(dose.displayTitle(l10n))
          : l10n.medicationNextDoseIn(durationUntil(dose.scheduledTime, now)),
      message: issued ? l10n.medicationWaitingConfirmation(careRecipientFirstName) : l10n.medicationWristbandWillNotify,
      tone: RoutineTone.yellow,
    );
  }
}

class _DoseItem extends StatelessWidget {
  final Reminder dose;
  final bool isNext;
  final bool isBusy;
  final VoidCallback onConfirm;
  final VoidCallback onDelete;

  const new({
    super.key,
    required this.dose,
    required this.isNext,
    required this.isBusy,
    required this.onConfirm,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final confirmedAt = dose.confirmedAt;
    final (state, badge, tone) = switch (dose.status) {
      ReminderStatus.confirmed => (TimelineState.done, l10n.medicationStatusTaken, RoutineTone.mint),
      ReminderStatus.missed => (TimelineState.missed, l10n.medicationStatusMissed, RoutineTone.orange),
      ReminderStatus.issued => (TimelineState.current, l10n.routineStatusPending, RoutineTone.yellow),
      ReminderStatus.reissued => (TimelineState.current, l10n.medicationStatusReissued, RoutineTone.orange),
      _ when isNext => (TimelineState.current, l10n.routineStatusNext, RoutineTone.yellow),
      _ => (TimelineState.upcoming, l10n.routineStatusScheduled, RoutineTone.muted),
    };
    return RoutineTimelineItem(
      time: formatClockTime(dose.scheduledTime),
      icon: Icons.medication_outlined,
      title: dose.displayTitle(l10n),
      detail: confirmedAt != null ? l10n.medicationConfirmedAt(formatClockTime(confirmedAt)) : dose.detailLine(l10n),
      badge: badge,
      badgeTone: tone,
      state: state,
      actionLabel: dose.canBeConfirmed ? l10n.medicationConfirmDose : null,
      isActionLoading: isBusy,
      onAction: onConfirm,
      // Only what is still ahead can be deleted; taken or missed doses stay in the record
      onDelete: dose.status.isPending ? onDelete : null,
      deleteTooltip: l10n.routineDeleteReminder,
    );
  }
}

/// "92% · 22 de 24 dosis confirmadas" over the last seven days.
class _WeeklyAdherenceCard extends StatelessWidget {
  final Adherence? adherence;

  const new({required this.adherence});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final mutedStyle = text.bodySmall?.copyWith(color: colors.onSurfaceVariant);
    final adherence = this.adherence;

    return RoutineCard(
      children: [
        if (adherence == null)
          Text(l10n.routineAdherenceUnavailable, style: mutedStyle)
        else if (!adherence.hasDueReminders)
          Text(l10n.medicationAdherenceNoDoses, style: mutedStyle)
        else ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${adherence.percentage}%', style: routineMetricStyle.copyWith(color: colors.onSurface)),
                    Text(l10n.medicationAdherenceConfirmed(adherence.confirmed, adherence.due), style: mutedStyle),
                  ],
                ),
              ),
              AdherenceBadge(percentage: adherence.percentage),
            ],
          ),
          const SizedBox(height: 12),
          RoutineProgressBar(percentage: adherence.percentage),
        ],
      ],
    );
  }
}

/// "Buen progreso" from 80%, "Regular" from 50%, "Requiere atención" below.
class AdherenceBadge extends StatelessWidget {
  final int percentage;

  const new({super.key, required this.percentage});

  @override
  Widget build(BuildContext context) {
    final tone = percentage >= 80
        ? RoutineTone.mint
        : percentage >= 50
        ? RoutineTone.yellow
        : RoutineTone.orange;
    return RoutineBadge(text: adherenceLabel(context.l10n, percentage), tone: tone);
  }
}
