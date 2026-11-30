import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/reminder.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_labels.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/routines/routines_state.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

/// "Lo próximo": the next pending routine of the day and today's progress, from Care Routines & Wellness.
class UpcomingCard extends StatelessWidget {
  // Null when nothing is pending for the rest of the day
  final Reminder? next;
  final RoutineCount today;
  // Time of the last refresh; "EN 25 MIN" is measured against it
  final DateTime now;
  final VoidCallback onNextTap;

  const new({super.key, required this.next, required this.today, required this.now, required this.onNextTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final next = this.next;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(GuardianRadius.large),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        children: [
          if (next != null)
            InkWell(
              onTap: onNextTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: GuardianColors.noticeContainer,
                        borderRadius: BorderRadius.circular(GuardianRadius.medium),
                      ),
                      child: Icon(next.type.icon, size: 22, color: GuardianColors.onNoticeContainer),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${formatClockTime(next.scheduledTime)} · ${timeUntil(l10n, next.scheduledTime, now)}',
                            style: dataLabelStyle.copyWith(color: GuardianColors.onNoticeContainer),
                          ),
                          Text(next.displayTitle(l10n), style: text.titleSmall?.copyWith(color: colors.onSurface)),
                          if (next.detailLine(l10n).isNotEmpty)
                            Text(
                              next.detailLine(l10n),
                              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18, color: colors.onSurfaceVariant),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.event_available_outlined, size: 22, color: colors.onSurfaceVariant),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      today.total == 0 ? l10n.routinesTodayEmpty : l10n.homeNoPendingRoutines,
                      style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          if (today.total > 0) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(GuardianRadius.subtle),
                    ),
                    child: Icon(Icons.check, size: 16, color: colors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      l10n.routinesCompletedOfTotal(today.completed, today.total),
                      style: text.bodyMedium?.copyWith(color: colors.onSurface),
                    ),
                  ),
                  Text('${today.percentage}%', style: dataLabelStyle.copyWith(color: colors.primary)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
