import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/care_routine_policies.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/local_time.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/domain/recurrence_frequency.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_banner.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_form_fields.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_form_layout.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_labels.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_message.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/common/routine_top_bar.dart';
import 'package:guardian_plus_app/features/care_routines_wellness/presentation/medication_form/medication_form_view_model.dart';
import 'package:guardian_plus_app/l10n/app_localizations.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

// Same limit as the platform's ScheduleReminderResource
const _maxTextLength = 255;

const _frequencies = [RecurrenceFrequency.daily, RecurrenceFrequency.weekly, RecurrenceFrequency.once];

/// Indications of the prototype, plus none. The platform keeps them as free text, so the label in the user's
/// language is what is sent.
enum _Instruction {
  afterLunch,
  beforeMeals,
  withFood,
  fasting,
  none;

  String label(AppLocalizations l10n) => switch (this) {
    _Instruction.none => l10n.medicationFormInstructionNone,
    _Instruction.afterLunch => l10n.medicationFormInstructionAfterLunch,
    _Instruction.beforeMeals => l10n.medicationFormInstructionBeforeMeals,
    _Instruction.withFood => l10n.medicationFormInstructionWithFood,
    _Instruction.fasting => l10n.medicationFormInstructionFasting,
  };
}

/// "Nueva toma". Goes back with the confirmation to show once the platform scheduled the dose.
class MedicationFormPage extends StatefulWidget {
  final MedicationFormViewModel viewModel;

  const new({super.key, required this.viewModel});

  @override
  State<MedicationFormPage> createState() => _MedicationFormPageState();
}

class _MedicationFormPageState extends State<MedicationFormPage> {
  late final MedicationFormViewModel _viewModel = widget.viewModel;

  // What the user is typing is purely visual state, so it lives here and not in the view model
  String _name = '';
  String _dosage = '';
  RecurrenceFrequency _frequency = RecurrenceFrequency.daily;
  Set<int> _days = {};
  LocalTime _time = const LocalTime(hour: 8, minute: 0);
  // Nothing is sent unless the family picks an indication
  _Instruction _instruction = _Instruction.none;
  // Errors only show after the first attempt, so an empty form does not start in red
  bool _showErrors = false;

  bool get _nameValid => _name.trim().isNotEmpty;

  bool get _daysValid => _frequency != RecurrenceFrequency.weekly || _days.isNotEmpty;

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
    final savedTime = _viewModel.state.savedTime;
    if (savedTime == null || !mounted) return;
    Navigator.pop(context, RoutineMessage(RoutineNotice.doseScheduled, time: formatTimeOfDay(savedTime)));
  }

  void _save() {
    setState(() => _showErrors = true);
    if (!_nameValid || !_daysValid) return;
    _viewModel.save(
      name: _name,
      dosage: _dosage,
      frequency: _frequency,
      days: _days,
      time: _time,
      instructions: _instruction == _Instruction.none ? null : _instruction.label(context.l10n),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: RoutineTopBar(
        title: l10n.medicationNewDose,
        subtitle: l10n.medicationFormSubtitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: RoutineMessageEffect(
        source: _viewModel,
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, child) => RoutineFormBody(
            saveLabel: l10n.medicationFormSave,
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
                  RoutineSelectField<RecurrenceFrequency>(
                    label: l10n.medicationFormFrequency,
                    options: _frequencies,
                    selected: _frequency,
                    optionLabel: (frequency) => _frequencyLabel(l10n, frequency),
                    onSelect: (frequency) => setState(() => _frequency = frequency),
                  ),
                  if (_frequency == RecurrenceFrequency.weekly)
                    _WeekdayPicker(
                      selected: _days,
                      showError: _showErrors && !_daysValid,
                      onToggle: (day) => setState(() {
                        _days = _days.contains(day) ? ({..._days}..remove(day)) : {..._days, day};
                      }),
                    ),
                ],
              ),
              RoutineFormSection(
                title: l10n.medicationFormScheduleSection,
                children: [
                  RoutineTimeField(
                    label: l10n.medicationFormTime,
                    value: _time,
                    onChanged: (time) => setState(() => _time = time),
                  ),
                  RoutineSelectField<_Instruction>(
                    label: l10n.medicationFormInstructions,
                    options: _Instruction.values,
                    selected: _instruction,
                    optionLabel: (option) => option.label(l10n),
                    onSelect: (option) => setState(() => _instruction = option),
                  ),
                ],
              ),
              RoutineFormSection(
                title: l10n.medicationFormWristbandSection,
                children: [
                  RoutineInfoLine(
                    icon: Icons.schedule,
                    text: l10n.medicationFormReissueInfo(CareRoutinePolicies.reminderReissueTolerance.inMinutes),
                  ),
                  if (_viewModel.state.stockFor(_name) case final stock?)
                    RoutineInfoLine(
                      icon: Icons.layers_outlined,
                      text: l10n.medicationFormStockLinked(stock.medicationName),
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

String _frequencyLabel(AppLocalizations l10n, RecurrenceFrequency frequency) {
  return switch (frequency) {
    RecurrenceFrequency.daily => l10n.medicationFormFrequencyDaily,
    RecurrenceFrequency.weekly => l10n.medicationFormFrequencyWeekly,
    RecurrenceFrequency.once => l10n.medicationFormFrequencyOnce,
  };
}

/// Chips "L M X J V S D" for "Días específicos".
class _WeekdayPicker extends StatelessWidget {
  final Set<int> selected;
  final bool showError;
  final ValueChanged<int> onToggle;

  const new({required this.selected, required this.showError, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var day = DateTime.monday; day <= DateTime.sunday; day++)
              FilterChip(
                selected: selected.contains(day),
                onSelected: (_) => onToggle(day),
                label: Text(weekdayInitial(context.l10n, day)),
                showCheckmark: false,
                shape: const StadiumBorder(),
                selectedColor: colors.primary,
                labelStyle: TextStyle(color: selected.contains(day) ? colors.onPrimary : colors.onSurface),
              ),
          ],
        ),
        if (showError)
          Text(
            context.l10n.medicationFormDaysError,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.error),
          ),
      ],
    );
  }
}
