import 'package:guardian_plus_app/features/care_routines_wellness/domain/medication_stock.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/medication_stock_repository.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/register_medication_stock_request.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/mappers/medication_stock_mapper.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/confirm_medication_acquisition_request_dto.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/medication_stock_api.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/infrastructure/remote/register_medication_stock_request_dto.dart';

class MedicationStockRepositoryImpl implements MedicationStockRepository {
  final MedicationStockApi api;

  const new({required this.api});

  @override
  Future<List<MedicationStock>> getMedicationStocks(String personUnderCareId) async {
    final dtos = await api.getMedicationStocks(personUnderCareId);
    return dtos.map((dto) => dto.toDomain()).toList();
  }

  @override
  Future<MedicationStock> registerMedicationStock(RegisterMedicationStockRequest request) async {
    final dosage = request.dosage?.trim();
    final dto = await api.registerMedicationStock(
      RegisterMedicationStockRequestDto(
        personUnderCareId: request.personUnderCareId,
        medicationName: request.medicationName.trim(),
        dosage: dosage == null || dosage.isEmpty ? null : dosage,
        dailyConsumption: request.dailyConsumption,
        packageSize: request.packageSize,
        initialDoses: request.initialDoses,
      ),
    );
    return dto.toDomain();
  }

  @override
  Future<MedicationStock> confirmMedicationAcquisition(String medicationStockId) async {
    final dto = await api.confirmMedicationAcquisition(medicationStockId, const ConfirmMedicationAcquisitionRequestDto());
    return dto.toDomain();
  }
}
