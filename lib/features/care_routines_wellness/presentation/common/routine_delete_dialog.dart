import 'package:flutter/material.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

/// Deleting a reminder also stops the rest of its series, so it is asked first. True when confirmed.
Future<bool> confirmReminderDeletion(BuildContext context, String title) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.routineDeleteDialogTitle(title)),
      content: Text(l10n.routineDeleteDialogMessage),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.commonCancel)),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.routineDeleteConfirm)),
      ],
    ),
  );
  return confirmed ?? false;
}
