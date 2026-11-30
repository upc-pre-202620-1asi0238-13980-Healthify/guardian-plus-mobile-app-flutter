import 'package:guardian_plus_app/features/care_routines_wellness/domain/medication_stock.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/register_medication_stock_request.dart';

abstract class MedicationStockRepository {
  Future<List<MedicationStock>> getMedicationStocks(String personUnderCareId);

  /// Starts tracking the doses left of a medication.
  Future<MedicationStock> registerMedicationStock(RegisterMedicationStockRequest request);

  /// "Añadir envase": a whole package is added to the remaining doses.
  Future<MedicationStock> confirmMedicationAcquisition(String medicationStockId);
}