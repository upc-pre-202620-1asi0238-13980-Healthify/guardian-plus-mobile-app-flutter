import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_form_fields.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_form_layout.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_top_bar.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/stock_form/stock_form_view_model.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

// Same limit as the platform's texts
const _maxTextLength = 255;
const _maxNumberLength = 6;

/// "Nuevo medicamento". Goes back with the confirmation to show once the platform registered the stock.
class StockFormPage extends StatefulWidget {
  final StockFormViewModel viewModel;

  const new({super.key, required this.viewModel});

  @override
  State<StockFormPage> createState() => _StockFormPageState();
}

class _StockFormPageState extends State<StockFormPage> {
  late final StockFormViewModel _viewModel = widget.viewModel;

  // What the user is typing is purely visual state, so it lives here and not in the view model
  String _name = '';
  String _dosage = '';
  String _dailyConsumption = '';
  String _packageSize = '';
  String _initialDoses = '';
  // Errors only show after the first attempt, so an empty form does not start in red
  bool _showErrors = false;

  // Either decimal separator, so "0,5" works on a Spanish keyboard
  double? get _dailyConsumptionValue => double.tryParse(_dailyConsumption.trim().replaceAll(',', '.'));

  int? get _packageSizeValue => int.tryParse(_packageSize.trim());

  int? get _initialDosesValue => int.tryParse(_initialDoses.trim());

  bool get _nameValid => _name.trim().isNotEmpty;

  bool get _dailyConsumptionValid => (_dailyConsumptionValue ?? 0) > 0;

  bool get _packageSizeValid => (_packageSizeValue ?? 0) > 0;

  // Optional: left empty, the platform starts with one full package
  bool get _initialDosesValid => _initialDoses.trim().isEmpty || _initialDosesValue != null;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_goBackWhenSaved);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_goBackWhenSaved);
    // The page owns its view model: every visit starts with a fresh one (registerFactory)
    _viewModel.dispose();
    super.dispose();
  }

  void _goBackWhenSaved() {
    if (!_viewModel.state.isSaved || !mounted) return;
    Navigator.pop(context, const RoutineMessage(RoutineNotice.stockRegistered));
  }

  void _save() {
    setState(() => _showErrors = true);
    if (!_nameValid || !_dailyConsumptionValid || !_packageSizeValid || !_initialDosesValid) return;
    _viewModel.save(
      name: _name,
      dosage: _dosage,
      dailyConsumption: _dailyConsumptionValue!,
      packageSize: _packageSizeValue!,
      initialDoses: _initialDoses.trim().isEmpty ? null : _initialDosesValue,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wholeNumber = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(_maxNumberLength)];
    return Scaffold(
      appBar: RoutineTopBar(
        title: l10n.stockNewMedication,
        subtitle: l10n.stockFormSubtitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: RoutineMessageEffect(
        source: _viewModel,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, child) => RoutineFormBody(
            saveLabel: l10n.stockFormSave,
            isSaving: _viewModel.state.isSaving,
            onSave: _save,
            children: [
              RoutineFormSection(
                title: l10n.medicationFormMedicationSection,
                children: [
                  RoutineTextField(
                    label: l10n.medicationFormName,
                    value: _name,
                    onChanged: (value) => setState(() => _name = value),
                    placeholder: l10n.medicationFormNameHint,
                    errorMessage: _showErrors && !_nameValid ? l10n.medicationFormNameError : null,
                    maxLength: _maxTextLength,
                    capitalization: TextCapitalization.words,
                  ),
                  RoutineTextField(
                    label: l10n.medicationFormDosage,
                    value: _dosage,
                    onChanged: (value) => _dosage = value,
                    placeholder: l10n.medicationFormDosageHint,
                    maxLength: _maxTextLength,
                  ),
                ],
              ),
              RoutineFormSection(
                title: l10n.stockFormStockSection,
                children: [
                  RoutineTextField(
                    label: l10n.stockFormDailyConsumption,
                    value: _dailyConsumption,
                    onChanged: (value) => setState(() => _dailyConsumption = value),
                    placeholder: l10n.stockFormDailyConsumptionHint,
                    errorMessage: _showErrors && !_dailyConsumptionValid ? l10n.stockFormDailyConsumptionError : null,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                      LengthLimitingTextInputFormatter(_maxNumberLength),
                    ],
                  ),
                  RoutineTextField(
                    label: l10n.stockFormPackageSize,
                    value: _packageSize,
                    onChanged: (value) => setState(() => _packageSize = value),
                    placeholder: l10n.stockFormPackageSizeHint,
                    errorMessage: _showErrors && !_packageSizeValid ? l10n.stockFormPackageSizeError : null,
                    keyboardType: TextInputType.number,
                    inputFormatters: wholeNumber,
                  ),
                  RoutineTextField(
                    label: l10n.stockFormInitialDoses,
                    value: _initialDoses,
                    onChanged: (value) => setState(() => _initialDoses = value),
                    placeholder: l10n.stockFormInitialDosesHint,
                    errorMessage: _showErrors && !_initialDosesValid ? l10n.stockFormInitialDosesError : null,
                    keyboardType: TextInputType.number,
                    inputFormatters: wholeNumber,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
