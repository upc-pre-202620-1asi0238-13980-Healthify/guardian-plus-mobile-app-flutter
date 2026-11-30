/// Same body as the platform's RegisterMedicationStockResource.
class RegisterMedicationStockRequestDto {
  final String personUnderCareId;
  final String medicationName;
  final String? dosage;
  final double dailyConsumption;
  final int packageSize;
  final int? initialDoses;

  const new({
    required this.personUnderCareId,
    required this.medicationName,
    required this.dosage,
    required this.dailyConsumption,
    required this.packageSize,
    required this.initialDoses,
  });

  Map<String, dynamic> toJson() {
    return {
      'personUnderCareId': personUnderCareId,
      'medicationName': medicationName,
      'dosage': ?dosage,
      'dailyConsumption': dailyConsumption,
      'packageSize': packageSize,
      'initialDoses': ?initialDoses,
    };
  }
}
