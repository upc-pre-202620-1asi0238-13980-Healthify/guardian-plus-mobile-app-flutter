import 'package:flutter/foundation.dart';
import 'package:guardian_plus_app/core/session/care_context.dart';
import 'package:guardian_plus_app/core/session/care_context_store.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/application/register_medication_stock_use_case.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/register_medication_stock_request.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/stock_form/stock_form_state.dart';

/// "Nuevo medicamento": registers the stock of a medication on the platform.
class StockFormViewModel extends ChangeNotifier implements RoutineMessageSource {
  final RegisterMedicationStockUseCase registerMedicationStock;
  final CareContextStore careContextStore;

  new({required this.registerMedicationStock, required this.careContextStore});

  // Whose data this screen shows: the signed-in account and the person under its care
  late final CareContext _careContext = careContextStore.require();

  StockFormState _state = const StockFormState();
  StockFormState get state => _state;

  bool _disposed = false;

  @override
  RoutineMessage? get message => _state.errorMessage;

  Future<void> save({
    required String name,
    required String dosage,
    required double dailyConsumption,
    required int packageSize,
    required int? initialDoses,
  }) async {
    if (_state.isSaving) return;
    _emit(_state.copyWith(isSaving: true, errorMessage: () => null));
    try {
      await registerMedicationStock.execute(
        RegisterMedicationStockRequest(
          personUnderCareId: _careContext.careRecipientProfileId,
          medicationName: name,
          dosage: dosage,
          dailyConsumption: dailyConsumption,
          packageSize: packageSize,
          initialDoses: initialDoses,
        ),
      );
      _emit(_state.copyWith(isSaving: false, isSaved: true));
    } catch (e) {
      _emit(
        _state.copyWith(isSaving: false, errorMessage: () => RoutineMessage.failure(e, RoutineNotice.registerStock)),
      );
    }
  }

  @override
  void onMessageShown() {
    _emit(_state.copyWith(errorMessage: () => null));
  }

  void _emit(StockFormState state) {
    // A request can finish after the user has left the screen
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
