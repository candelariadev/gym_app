import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../workout/presentation/training_method_fields.dart';

class MethodSettingsFields extends StatelessWidget {
  const MethodSettingsFields({
    super.key,
    required this.methodId,
    required this.fields,
    required this.values,
    required this.exercises,
    required this.seriesCount,
    required this.onChanged,
  });

  final String? methodId;
  final List<WorkoutMethodField> fields;
  final Map<WorkoutMethodField, String> values;
  final Map<String, String> exercises;
  final int seriesCount;
  final void Function(WorkoutMethodField, String) onChanged;

  static List<String> parse(WorkoutMethodField field, String raw) {
    final parts = switch (field.kind) {
      MethodFieldKind.counts ||
      MethodFieldKind.loads => raw.split(RegExp(r'[;\r\n]+')),
      MethodFieldKind.lines => raw.split(RegExp(r'[\r\n]+')),
      _ => [raw],
    };
    return parts
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final field in fields)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.small),
            child: _buildField(field, l10n),
          ),
      ],
    );
  }

  Widget _buildField(WorkoutMethodField field, AppLocalizations l10n) {
    final selected = values[field];
    if (field == WorkoutMethodField.pumpTarget) {
      return _pumpTarget(field, selected, l10n);
    }
    if (field.kind == MethodFieldKind.exercise) {
      return DropdownButtonFormField<String>(
        key: ValueKey(field),
        isExpanded: true,
        initialValue: exercises.containsKey(selected) ? selected : null,
        decoration: InputDecoration(labelText: field.label(l10n)),
        items: [
          for (final entry in exercises.entries)
            DropdownMenuItem(
              value: entry.key,
              child: Text(entry.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) => onChanged(field, value ?? ''),
        validator: (id) {
          if (id == null || !exercises.containsKey(id)) {
            return l10n.methodSettingExerciseRequired;
          }
          final duplicate = fields
              .where(
                (other) =>
                    other != field && other.kind == MethodFieldKind.exercise,
              )
              .any((other) => values[other] == id);
          return duplicate ? l10n.methodSettingExerciseRequired : null;
        },
      );
    }

    final range = _range(field);
    final list =
        field.kind == MethodFieldKind.counts ||
        field.kind == MethodFieldKind.loads;
    final lines = field.kind == MethodFieldKind.lines;
    final units = switch (field.kind) {
      MethodFieldKind.load || MethodFieldKind.loads => 'kg',
      MethodFieldKind.seconds => l10n.methodSettingSecondsUnit,
      _ =>
        field == WorkoutMethodField.totalMinutes
            ? l10n.methodSettingMinutesUnit
            : null,
    };
    return TextFormField(
      key: ValueKey(field),
      initialValue: selected,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      keyboardType: list || lines
          ? TextInputType.multiline
          : range == null
          ? TextInputType.text
          : TextInputType.numberWithOptions(
              decimal: field.kind == MethodFieldKind.load,
            ),
      maxLines: lines ? 4 : 1,
      minLines: lines ? 2 : 1,
      decoration: InputDecoration(
        labelText: field.label(l10n),
        suffixText: units,
        helperMaxLines: 2,
        errorMaxLines: 3,
        helperText: list
            ? l10n.methodSettingListHelp
            : lines
            ? l10n.methodSettingLineHelp
            : range == null
            ? null
            : l10n.methodSettingNumberRange(range.$1, range.$2),
      ),
      onChanged: (raw) => onChanged(field, raw),
      validator: (raw) => _validate(field, raw ?? '', l10n),
    );
  }

  Widget _pumpTarget(
    WorkoutMethodField field,
    String? raw,
    AppLocalizations l10n,
  ) {
    return FormField<int>(
      key: ValueKey(field),
      initialValue: int.tryParse(raw ?? ''),
      validator: (value) => value != null && (value < 1 || value > 10)
          ? l10n.seriesPumpInvalid
          : null,
      builder: (state) {
        final theme = Theme.of(state.context);
        return InputDecorator(
          decoration: InputDecoration(
            labelText: field.label(l10n),
            errorText: state.errorText,
            border: const OutlineInputBorder(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.xSmall,
                runSpacing: AppSpacing.xSmall,
                children: [
                  for (var level = 1; level <= 10; level++)
                    ChoiceChip(
                      label: Text('$level'),
                      selected: state.value == level,
                      onSelected: (selected) {
                        state.didChange(selected ? level : null);
                        onChanged(field, selected ? '$level' : '');
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.small),
              Text(l10n.seriesPumpScaleHint, style: theme.textTheme.bodySmall),
            ],
          ),
        );
      },
    );
  }

  (int, int)? _range(WorkoutMethodField field) {
    if (field == WorkoutMethodField.referenceSet) return (1, seriesCount);
    if (field == WorkoutMethodField.rounds ||
        field == WorkoutMethodField.totalMinutes) {
      return (1, 100);
    }
    if (field == WorkoutMethodField.holdSeconds ||
        field == WorkoutMethodField.workSeconds ||
        field == WorkoutMethodField.totalSeconds) {
      return (1, 3600);
    }
    return switch (field.kind) {
      MethodFieldKind.count || MethodFieldKind.counts => (1, 1000),
      MethodFieldKind.seconds => (0, 3600),
      MethodFieldKind.load || MethodFieldKind.loads => (0, 10000),
      MethodFieldKind.reserve => (0, 20),
      _ => null,
    };
  }

  String? _validate(
    WorkoutMethodField field,
    String raw,
    AppLocalizations l10n,
  ) {
    final entries = parse(field, raw);
    if (entries.length > 20) return l10n.methodSettingListLimit;
    final range = _range(field);
    if (range != null) {
      for (final entry in entries) {
        final number =
            field.kind == MethodFieldKind.load ||
                field.kind == MethodFieldKind.loads
            ? double.tryParse(entry.replaceAll(',', '.'))
            : int.tryParse(entry);
        if (number == null ||
            !number.isFinite ||
            number < range.$1 ||
            number > range.$2) {
          return l10n.methodSettingNumberRange(range.$1, range.$2);
        }
      }
    } else if (entries.any((entry) => entry.length > 180)) {
      return field.kind == MethodFieldKind.lines
          ? l10n.methodSettingInvalidText
          : l10n.methodSettingSingleText;
    }

    final matching = switch (field) {
      WorkoutMethodField.dropLoads => WorkoutMethodField.dropBlocks,
      WorkoutMethodField.dropBlocks => WorkoutMethodField.dropLoads,
      WorkoutMethodField.zoneOrder => WorkoutMethodField.blockReps,
      WorkoutMethodField.blockReps when methodId == 'j_reps' =>
        WorkoutMethodField.zoneOrder,
      _ => null,
    };
    if (matching != null &&
        entries.length != parse(matching, values[matching] ?? '').length) {
      return methodId == 'j_reps'
          ? l10n.methodSettingZones
          : l10n.methodSettingPairs;
    }
    if (methodId == 'one_by_100' &&
        field == WorkoutMethodField.blockReps &&
        entries.isNotEmpty &&
        entries.map(int.parse).reduce((a, b) => a + b) != 100) {
      return l10n.methodSettingHundred;
    }
    return null;
  }
}
