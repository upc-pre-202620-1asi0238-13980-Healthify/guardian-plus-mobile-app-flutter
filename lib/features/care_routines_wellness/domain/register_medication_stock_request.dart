/// What the family enters to start tracking the doses left of a medication.
class RegisterMedicationStockRequest {
  final String personUnderCareId;
  final String medicationName;
  final String? dosage;
  // Doses taken per day, e.g. 2 for one tablet every twelve hours or 0.5 for one every other day
  final double dailyConsumption;
  // Doses added by each "Añadir envase"
  final int packageSize;
  // Doses at hand today; without them the platform starts with one full package
  final int? initialDoses;

  const new({
    required this.personUnderCareId,
    required this.medicationName,
    this.dosage,
    required this.dailyConsumption,
    required this.packageSize,
    this.initialDoses,
  });
}
