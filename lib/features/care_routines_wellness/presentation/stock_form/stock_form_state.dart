import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';

class StockFormState {
  const new({this.isSaving = false, this.errorMessage, this.isSaved = false});

  final bool isSaving;
  final RoutineMessage? errorMessage;
  // Set once the platform registered the stock, so the screen can go back
  final bool isSaved;

  StockFormState copyWith({bool? isSaving, ValueGetter<RoutineMessage?>? errorMessage, bool? isSaved}) {
    return StockFormState(
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      isSaved: isSaved ?? this.isSaved,
    );
  }
}
