import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/routine_builder_models.dart';
import '../../../workout/presentation/training_method_fields.dart';
import 'ascending_load_fields.dart';
import 'method_settings_fields.dart';
import 'series_formula_fields.dart';
import 'working_load_dialog.dart';

typedef ExercisePrescription = ({
  List<WorkoutSetTarget> targets,
  List<WorkoutMethodSetting> settings,
});

enum SeriesTargetMode {
  standard,
  ascending,
  waves,
  chains,
  pump,
  ladder,
  fixedPyramid;

  static SeriesTargetMode forMethod(TrainingMethod? method) {
    if (method?.origin != TrainingMethodOrigin.base) return standard;
    return switch (method?.id) {
      'ramping' => ascending,
      'wave_loading' => waves,
      'accommodating_resistance' => chains,
      'max_pump' => pump,
      'ladder' => ladder,
      'false_pyramid' => fixedPyramid,
      _ => standard,
    };
  }

  String title(AppLocalizations strings) => switch (this) {
    standard => strings.seriesTargetsTitle,
    ascending => strings.seriesAscendingTitle,
    waves => strings.seriesWavesTitle,
    chains => strings.seriesChainsTitle,
    pump => strings.seriesPumpTitle,
    ladder => strings.seriesLadderTitle,
    fixedPyramid => strings.seriesPyramidTitle,
  };
}

class SeriesTargetsEditor extends StatefulWidget {
  const SeriesTargetsEditor({
    super.key,
    required this.exercise,
    required this.mode,
    this.calculations,
    this.methodName,
    this.loadFormula,
    this.fields = const [],
    this.exerciseOptions = const {},
  });

  final RoutineExerciseDraft exercise;
  final SeriesTargetMode mode;
  final RoutineCalculations? calculations;
  final String? methodName;
  final TrainingLoadFormula? loadFormula;
  final List<WorkoutMethodField> fields;
  final Map<String, String> exerciseOptions;

  @override
  State<SeriesTargetsEditor> createState() => _SeriesTargetsEditorState();
}

class _SeriesTargetsEditorState extends State<SeriesTargetsEditor> {
  final _form = GlobalKey<FormState>();
  static const _initialKey = 'initialLoadKg';
  static const _incrementKey = 'loadIncrementKg';
  static const _maxWeight = 10000.0;

  int _loadRevision = 0;
  int _settingsRevision = 0;
  late final TextEditingController _initial;
  late final TextEditingController _increment;

  @override
  void initState() {
    super.initState();
    var initial = '';
    var increment = '';
    if (_canCalculate) {
      initial = _savedValue(_initialKey);
      increment = _savedValue(_incrementKey);
      if (initial.isEmpty && increment.isEmpty) {
        final weights = widget.exercise.seriesTargets
            .map((target) => target.weightKg)
            .toList();
        final first = weights.firstOrNull;
        final step = weights.length > 1 && first != null && weights[1] != null
            ? weights[1]! - first
            : null;
        if (first != null &&
            (weights.length == 1 ||
                (step != null &&
                    step > 0 &&
                    weights.indexed.every((entry) {
                      final (index, weight) = entry;
                      return weight != null &&
                          (weight - (first + index * step)).abs() < 0.00000001;
                    })))) {
          final format = NumberFormat('0.########');
          initial = format.format(first);
          increment = step == null ? '' : format.format(step);
        }
      }
    }
    _initial = TextEditingController(text: initial);
    _increment = TextEditingController(text: increment);
  }

  @override
  void dispose() {
    _initial.dispose();
    _increment.dispose();
    super.dispose();
  }

  String _savedValue(String key) =>
      widget.exercise.methodSettings
          .where((setting) => setting.key == key)
          .firstOrNull
          ?.values
          .firstOrNull ??
      '';

  late final _methodValues = <WorkoutMethodField, String>{
    for (final field in widget.fields)
      if (widget.exercise.methodSettings
              .where((setting) => setting.key == field.name)
              .firstOrNull
          case final setting?)
        field: setting.values.join(
          field.kind == MethodFieldKind.lines ? '\n' : '; ',
        ),
  };

  TrainingLoadFormula? get _seriesFormula {
    final formula = widget.loadFormula;
    return formula != null && formula.inputs.isNotEmpty ? formula : null;
  }

  late final _formulaInputs = <TrainingFormulaInput, String>{
    for (final input
        in _seriesFormula?.inputs ?? const <TrainingFormulaInput>[])
      input: _initialFormulaValue(input),
  };

  String _initialFormulaValue(TrainingFormulaInput input) {
    final saved = _savedValue(input.settingKey);
    if (saved.isNotEmpty) return saved;
    return switch (input) {
      TrainingFormulaInput.firstReps ||
      TrainingFormulaInput.dropBlockReps => widget.exercise.reps.toString(),
      TrainingFormulaInput.waveStepKg => '0',
      TrainingFormulaInput.repStep when _hasWaves => '0',
      TrainingFormulaInput.waveSize =>
        widget.exercise.sets.clamp(2, 100).toString(),
      TrainingFormulaInput.waves => '1',
      TrainingFormulaInput.blocks => '3',
      TrainingFormulaInput.minutes => _savedValue(
        WorkoutMethodField.totalMinutes.name,
      ),
      _ => '',
    };
  }

  bool get _formulaEnabled {
    final formula = _seriesFormula;
    return formula != null &&
        (_formulaInputs[formula.activationInput]?.trim().isNotEmpty ?? false);
  }

  bool get _formulaControlsCount =>
      _formulaEnabled && _seriesFormula!.setsCountIsCalculated;

  TrainingFormulaPlan? _calculatePlan(int count) => _formulaEnabled
      ? _seriesFormula!.calculate(_formulaInputs, currentSetCount: count)
      : null;

  void _editFormula(TrainingFormulaInput input, String value) {
    setState(() {
      _formulaInputs[input] = value;
      if (input == TrainingFormulaInput.minutes && value.trim().isEmpty) {
        _methodValues.remove(WorkoutMethodField.totalMinutes);
      }
      final plan = _calculatePlan(_rows.length);
      if (plan == null) return;

      if (plan.sets.isNotEmpty) {
        while (_rows.length < plan.sets.length) {
          _rows.add(_TargetRow(widget.exercise.reps, startsWave: false));
        }
        if (_rows.length > plan.sets.length) {
          _rows.removeRange(plan.sets.length, _rows.length);
        }
        for (final (index, target) in plan.sets.indexed) {
          final startsWave =
              index > 0 &&
              target.waveNumber != null &&
              target.waveNumber != plan.sets[index - 1].waveNumber;
          _rows[index].apply(target, startsWave: startsWave);
        }
        _loadRevision++;
      }
      if (plan.settings.isNotEmpty) {
        for (final field in widget.fields) {
          if (plan.settings[field.name] case final values?) {
            _methodValues[field] = values.join('; ');
          }
        }
        _settingsRevision++;
      }
    });
  }

  List<WorkoutMethodSetting> _settings({bool clearFormula = false}) {
    if (_canCalculate) {
      final initial = _load(_initial.text);
      final increment = _load(_increment.text);
      return [
        ...widget.exercise.methodSettings.where(
          (setting) =>
              setting.key != _initialKey && setting.key != _incrementKey,
        ),
        if (!clearFormula && initial != null)
          WorkoutMethodSetting(_initialKey, [initial.toString()]),
        if (!clearFormula && increment != null)
          WorkoutMethodSetting(_incrementKey, [increment.toString()]),
      ];
    }
    final handledKeys = {
      ...widget.fields.map((field) => field.name),
      ..._formulaInputs.keys.map((input) => input.settingKey),
    };
    return List.unmodifiable([
      ...widget.exercise.methodSettings.where(
        (setting) => !handledKeys.contains(setting.key),
      ),
      if (!clearFormula && _formulaEnabled)
        for (final entry in _formulaInputs.entries)
          if (entry.key.parse(entry.value) case final value?)
            WorkoutMethodSetting(entry.key.settingKey, [value.toString()]),
      for (final field in widget.fields)
        if (MethodSettingsFields.parse(field, _methodValues[field] ?? '')
            case final values when values.isNotEmpty)
          WorkoutMethodSetting(field.name, values),
    ]);
  }

  late final _rows = List.generate(widget.exercise.sets, (index) {
    final targets = widget.exercise.seriesTargets;
    final target = index < targets.length ? targets[index] : null;
    return _TargetRow(
      target?.reps ?? widget.exercise.reps,
      weight: target?.weightKg,
      chains: target?.chainWeightKg,
      startsWave:
          index > 0 &&
          target?.waveNumber != null &&
          target!.waveNumber != targets[index - 1].waveNumber,
    );
  });

  bool get _hasWaves => widget.mode == SeriesTargetMode.waves;
  bool get _hasChains => widget.mode == SeriesTargetMode.chains;
  bool get _isAscending => widget.mode == SeriesTargetMode.ascending;
  bool get _canCalculate =>
      _isAscending && widget.loadFormula == TrainingLoadFormula.linearAscending;
  bool get _hasFormulaInput =>
      _initial.text.trim().isNotEmpty || _increment.text.trim().isNotEmpty;
  bool get _hasFixedLoad => switch (widget.mode) {
    SeriesTargetMode.ladder || SeriesTargetMode.fixedPyramid => true,
    _ => false,
  };

  Future<void> _calculateLoads(RoutineCalculations calculations) async {
    final weights = await showDialog<List<double>>(
      context: context,
      builder: (_) => WorkingLoadDialog(
        calculations: calculations,
        count: _rows.length,
        fixed: _hasFixedLoad,
      ),
    );
    if (!mounted || weights == null) return;
    setState(() {
      for (final (i, w) in weights.indexed) {
        _rows[i].weight = w.toString();
      }
      _loadRevision++;
    });
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    var wave = 1;
    final targets = <WorkoutSetTarget>[];
    final keepWaves =
        _hasWaves ||
        widget.exercise.seriesTargets.any(
          (target) => target.waveNumber != null,
        );
    for (final row in _rows) {
      if (row.startsWave) wave++;
      targets.add(
        WorkoutSetTarget(
          reps: int.parse(row.reps.trim()),
          weightKg: _load(_hasFixedLoad ? _rows.first.weight : row.weight),
          chainWeightKg: _load(row.chains),
          waveNumber: keepWaves ? wave : null,
        ),
      );
    }
    Navigator.pop<ExercisePrescription>(context, (
      targets: List.unmodifiable(targets),
      settings: _settings(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final strings = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final format = NumberFormat('0.########', l10n.localeName);
    final formula = _seriesFormula;
    final plan = _calculatePlan(_rows.length);
    final visibleFields = formula == TrainingLoadFormula.minuteRounds
        ? widget.fields
              .where((field) => field != WorkoutMethodField.totalMinutes)
              .toList()
        : widget.fields;
    String? loadError(String? raw, {int? ascendingIndex}) {
      if (ascendingIndex != null && (raw == null || raw.trim().isEmpty)) {
        return l10n.seriesAscendingLoadRequired;
      }
      if (raw == null || raw.trim().isEmpty) return null;
      final parsed = _load(raw);
      if (!_validLoad(parsed)) {
        return l10n.seriesTargetInvalidLoad;
      }
      if (ascendingIndex != null && ascendingIndex > 0) {
        final previous = _load(_rows[ascendingIndex - 1].weight);
        if (previous != null && parsed! <= previous) {
          return l10n.seriesAscendingOrderError;
        }
      }
      return null;
    }

    Widget loadField(
      String label,
      String initial,
      ValueChanged<String> onChanged, {
      int? rowIndex,
      int? ascendingIndex,
    }) {
      final value = _load(initial);
      return TextFormField(
        key: ValueKey((label, _loadRevision, rowIndex)),
        initialValue: value == null ? '' : format.format(value),
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, suffixText: 'kg'),
        onChanged: onChanged,
        validator: (value) => loadError(value, ascendingIndex: ascendingIndex),
      );
    }

    var wave = 1;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.92,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.mode == SeriesTargetMode.standard &&
                                widget.methodName != null
                            ? l10n.methodSettingsTitle(widget.methodName!)
                            : widget.mode.title(l10n),
                        style: text.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: strings.cancelButtonLabel,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Form(
                    key: _form,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(widget.exercise.name, style: text.titleMedium),
                        if (formula != null) ...[
                          const SizedBox(height: AppSpacing.small),
                          SeriesFormulaFields(
                            formula: formula,
                            values: _formulaInputs,
                            enabled: _formulaEnabled,
                            plan: plan,
                            onChanged: _editFormula,
                          ),
                        ],
                        if (visibleFields.isNotEmpty)
                          MethodSettingsFields(
                            key: ValueKey(_settingsRevision),
                            methodId: widget.exercise.trainingMethodId,
                            fields: visibleFields,
                            values: _methodValues,
                            exercises: widget.exerciseOptions,
                            seriesCount: _rows.length,
                            onChanged: (field, value) =>
                                _methodValues[field] = value,
                          ),
                        if (_canCalculate) ...[
                          const SizedBox(height: AppSpacing.medium),
                          AscendingLoadFields(
                            initial: _initial,
                            increment: _increment,
                            onChanged: _refreshAscendingLoads,
                            validateInitial: (_) {
                              if (!_hasFormulaInput ||
                                  _validLoad(_load(_initial.text))) {
                                return null;
                              }
                              return l10n.seriesTargetInvalidLoad;
                            },
                            validateIncrement: (_) {
                              if (!_hasFormulaInput) return null;
                              final step = _load(_increment.text);
                              if (!(_rows.length == 1 &&
                                      _increment.text.trim().isEmpty) &&
                                  (!_validLoad(step) || step! <= 0)) {
                                return l10n.seriesAscendingIncrementError;
                              }
                              if ((_calculateWeight(_rows.length - 1) ?? 0) >
                                  _maxWeight) {
                                return l10n.seriesAscendingOverflowError;
                              }
                              return null;
                            },
                          ),
                        ] else if (_isAscending)
                          Text(l10n.seriesAscendingManualHint),
                        if (_hasChains) Text(l10n.seriesTargetsChainsHelp),
                        if (_hasWaves && !_formulaControlsCount)
                          Text(l10n.seriesTargetsWavesHelp),
                        if (widget.mode == SeriesTargetMode.ladder)
                          Text(l10n.seriesLadderHint),
                        if (widget.mode == SeriesTargetMode.fixedPyramid)
                          Text(l10n.seriesPyramidHint),
                        if (widget.calculations case final calc?
                            when !_formulaEnabled &&
                                !(_canCalculate && _hasFormulaInput))
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: OutlinedButton.icon(
                              onPressed: () => _calculateLoads(calc),
                              icon: const Icon(Icons.calculate_outlined),
                              label: Text(l10n.routineCalcLoad),
                            ),
                          ),
                        if (_hasFixedLoad) ...[
                          const SizedBox(height: AppSpacing.medium),
                          loadField(
                            l10n.seriesBaseWeightLabel,
                            _rows.first.weight,
                            (value) => _rows.first.weight = value,
                          ),
                        ],
                        for (final (index, row) in _rows.indexed) ...[
                          if (_hasWaves && (index == 0 || row.startsWave))
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.medium,
                              ),
                              child: Text(
                                l10n.seriesWaveLabel(
                                  index == 0 ? wave : ++wave,
                                ),
                                style: text.titleMedium,
                              ),
                            ),
                          const SizedBox(height: AppSpacing.small),
                          GymSurface(
                            padding: const EdgeInsets.all(AppSpacing.medium),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.setLabel(index + 1),
                                  style: text.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.small),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        key: ValueKey((_loadRevision, index)),
                                        initialValue: row.reps,
                                        onTapOutside: (_) => FocusManager
                                            .instance
                                            .primaryFocus
                                            ?.unfocus(),
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          labelText: l10n.repsLabel,
                                        ),
                                        onChanged: (value) => row.reps = value,
                                        validator: (raw) {
                                          final reps = int.tryParse(
                                            raw?.trim() ?? '',
                                          );
                                          return reps != null &&
                                                  reps >= 1 &&
                                                  reps <= 1000
                                              ? null
                                              : l10n.seriesTargetInvalidReps;
                                        },
                                      ),
                                    ),
                                    if (!_hasFixedLoad) ...[
                                      const SizedBox(width: AppSpacing.small),
                                      Expanded(
                                        child: loadField(
                                          _hasChains
                                              ? l10n.seriesBaseWeightLabel
                                              : _isAscending
                                              ? l10n.seriesPrescribedLoad
                                              : l10n.weightLabel,
                                          row.weight,
                                          (value) => row.weight = value,
                                          rowIndex: index,
                                          ascendingIndex: _isAscending
                                              ? index
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (_hasChains) ...[
                                  const SizedBox(height: AppSpacing.small),
                                  loadField(
                                    l10n.seriesChainWeightLabel,
                                    row.chains,
                                    (value) => row.chains = value,
                                    rowIndex: index,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.small),
                        if (!_formulaControlsCount)
                          Wrap(
                            spacing: AppSpacing.small,
                            children: [
                              OutlinedButton(
                                onPressed: _rows.length >= 100
                                    ? null
                                    : () => _add(),
                                child: Text(l10n.seriesTargetAddSet),
                              ),
                              if (_hasWaves)
                                OutlinedButton(
                                  onPressed: _rows.length >= 100
                                      ? null
                                      : () => _add(newWave: true),
                                  child: Text(l10n.seriesTargetAddWave),
                                ),
                              TextButton(
                                onPressed: _rows.length <= 1
                                    ? null
                                    : _removeLast,
                                child: Text(l10n.seriesTargetRemoveSet),
                              ),
                            ],
                          ),
                        if (widget.exercise.seriesTargets.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              if (!_form.currentState!.validate()) return;
                              Navigator.pop<ExercisePrescription>(context, (
                                targets: const [],
                                settings: _settings(clearFormula: true),
                              ));
                            },
                            child: Text(l10n.seriesTargetUseUniform),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton(
                  onPressed: _save,
                  child: Text(l10n.seriesTargetApply),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double? _calculateWeight(int index) {
    if (!_canCalculate) return null;
    final initial = _load(_initial.text);
    final increment = _load(_increment.text);
    if (!_validLoad(initial) ||
        (_rows.length > 1 && (!_validLoad(increment) || increment! <= 0))) {
      return null;
    }
    return widget.loadFormula!.weightForSet(
      initialKg: initial!,
      incrementKg: increment ?? 0,
      index: index,
    );
  }

  void _refreshAscendingLoads() {
    final last = _rows.length - 1;
    if (!_validLoad(_calculateWeight(last))) return;
    setState(() {
      for (final (index, row) in _rows.indexed) {
        row.weight = _calculateWeight(index).toString();
      }
      _loadRevision++;
    });
  }

  void _add({bool newWave = false}) {
    setState(() {
      final row = _TargetRow(widget.exercise.reps, startsWave: newWave);
      _rows.add(row);
      final plan = _calculatePlan(_rows.length);
      if (plan != null && plan.sets.isNotEmpty) {
        row.apply(plan.sets.last, startsWave: newWave);
      }
      final weight = _calculateWeight(_rows.length - 1);
      if (_validLoad(weight)) row.weight = weight.toString();
    });
  }

  void _removeLast() {
    setState(_rows.removeLast);
  }

  static bool _validLoad(double? value) =>
      value != null && value.isFinite && value >= 0 && value <= _maxWeight;

  static double? _load(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));
}

class _TargetRow {
  _TargetRow(
    int initialReps, {
    double? weight,
    double? chains,
    required this.startsWave,
  }) : reps = initialReps.toString(),
       weight = weight?.toString() ?? '',
       chains = chains?.toString() ?? '';

  String reps;
  String weight;
  String chains;
  bool startsWave;

  void apply(TrainingFormulaSet target, {required bool startsWave}) {
    if (target.reps case final newReps?) reps = newReps.toString();
    if (target.weightKg case final newWeight?) weight = newWeight.toString();
    if (target.chainWeightKg case final newChains?) {
      chains = newChains.toString();
    }
    if (target.waveNumber != null) this.startsWave = startsWave;
  }
}
