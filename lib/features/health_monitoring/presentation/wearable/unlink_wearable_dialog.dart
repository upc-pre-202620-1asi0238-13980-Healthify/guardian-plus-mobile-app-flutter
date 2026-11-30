import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/theme.dart';

/// Confirmation before unlinking the wristband: from then on its readings stop reaching Guardian+.
Future<bool> showUnlinkWearableDialog(
  BuildContext context, {
  required String serialNumber,
  required String careRecipientFirstName,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('¿Desvincular la pulsera?'),
      content: Text(
        'Guardian+ dejará de recibir las lecturas de $careRecipientFirstName desde $serialNumber. Su historial se '
        'conserva y podrás vincularla de nuevo con su número de serie.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Desvincular', style: TextStyle(color: GuardianColors.destructive)),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
