import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';

class AppointmentFormState {
  const new({this.isSaving = false, this.errorMessage, this.saved = false});

  final bool isSaving;
  final RoutineMessage? errorMessage;
  // Set once the platform scheduled the appointment, so the screen can go back
  final bool saved;

  AppointmentFormState copyWith({bool? isSaving, ValueGetter<RoutineMessage?>? errorMessage, bool? saved}) {
    return AppointmentFormState(
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      saved: saved ?? this.saved,
    );
  }
}
