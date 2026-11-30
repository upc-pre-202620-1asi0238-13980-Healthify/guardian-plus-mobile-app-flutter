import 'package:guardian_plus_app/features/care_routines_wellness/domain/medication_stock.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/medication_stock_repository.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/register_medication_stock_request.dart';

/// "Nuevo medicamento": starts tracking how many doses are left and how long they last.
class RegisterMedicationStockUseCase {
  final MedicationStockRepository repository;

  const new({required this.repository});

  Future<MedicationStock> execute(RegisterMedicationStockRequest request) {
    return repository.registerMedicationStock(request);
  }
}
