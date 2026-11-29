import 'package:flutter/widgets.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

String localizeAuthMessage(BuildContext context, String message) {
  switch (message.trim()) {
    case 'Completa todos los campos para continuar':
    case 'Completa todos los campos para continuar.':
      return context.l10n.authCompleteFields;

    case 'Ingresa un correo electrónico válido':
      return context.l10n.authInvalidEmail;

    case 'La contraseña debe tener al menos 8 caracteres':
      return context.l10n.authPasswordTooShort;

    case 'Las contraseñas no coinciden':
      return context.l10n.authPasswordsMismatch;

    case 'Ya existe una cuenta con este correo':
      return context.l10n.authEmailTaken;

    case 'Te enviamos un nuevo código.':
      return context.l10n.otpNewCodeSent;

    default:
      return message;
  }
}
