import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/local_time.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/medication_stock.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';

class MedicationFormState {
  const new({this.isSaving = false, this.errorMessage, this.savedTime, this.stocks = const []});

  final bool isSaving;
  final RoutineMessage? errorMessage;
  // Set once the platform scheduled the dose, so the screen can go back
  final LocalTime? savedTime;
  // Stocks of the person under care, so a new dose is discounted from the one of the same medication
  final List<MedicationStock> stocks;

  /// The stock of the medication named [name], ignoring case and surrounding spaces; null if none.
  MedicationStock? stockFor(String name) {
    final key = name.trim().toLowerCase();
    if (key.isEmpty) return null;
    return stocks.where((stock) => stock.medicationName.trim().toLowerCase() == key).firstOrNull;
  }

  MedicationFormState copyWith({
    bool? isSaving,
    ValueGetter<RoutineMessage?>? errorMessage,
    ValueGetter<LocalTime?>? savedTime,
    List<MedicationStock>? stocks,
  }) {
    return MedicationFormState(
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      savedTime: savedTime != null ? savedTime() : this.savedTime,
      stocks: stocks ?? this.stocks,
    );
  }
}
