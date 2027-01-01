import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';

class SeriesFormulaFields extends StatelessWidget {
  const SeriesFormulaFields({
    super.key,
    required this.formula,
    required this.values,
    required this.enabled,
    required this.plan,
    required this.onChanged,
  });

  final TrainingLoadFormula formula;
  final Map<TrainingFormulaInput, String> values;
  final bool enabled;
  final TrainingFormulaPlan? plan;
  final void Function(TrainingFormulaInput, String) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return GymSurface(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.seriesFormulaTitle, style: text.titleSmall),
          Text(l10n.seriesFormulaHelp, style: text.bodySmall),
          for (final input in formula.inputs)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.small),
              child: TextFormField(
                key: ValueKey(input),
                initialValue: values[input],
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                keyboardType: TextInputType.numberWithOptions(
                  decimal: input.decimal,
                  signed: input.min < 0,
                ),
                decoration: InputDecoration(
                  labelText: _label(l10n, input),
                  suffixText: input.decimal ? 'kg' : null,
                  errorMaxLines: 3,
                ),
                onChanged: (value) => onChanged(input, value),
                validator: (_) {
                  if (!enabled) return null;
                  if (input.parse(values[input] ?? '') == null) {
                    return l10n.seriesFormulaInputInvalid;
                  }
                  if (input == formula.inputs.last &&
                      plan == null &&
                      formula.inputs.every(
                        (other) => other.parse(values[other] ?? '') != null,
                      )) {
                    return l10n.seriesFormulaInvalidResult;
                  }
                  return null;
                },
              ),
            ),
          if (plan != null && formula.setsCountIsCalculated) ...[
            const SizedBox(height: AppSpacing.small),
            Text(
              l10n.seriesTargetCount(plan!.sets.length),
              style: text.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  String _label(AppLocalizations l10n, TrainingFormulaInput input) =>
      switch (input) {
        TrainingFormulaInput.baseKg => l10n.seriesAscendingInitial,
        TrainingFormulaInput.loadStepKg => l10n.seriesFormulaLoadStep,
        TrainingFormulaInput.waveStepKg => l10n.seriesFormulaWaveStep,
        TrainingFormulaInput.chainsKg => l10n.seriesFormulaChains,
        TrainingFormulaInput.dropKg => l10n.seriesFormulaDrop,
        TrainingFormulaInput.firstReps => l10n.seriesFormulaFirstReps,
        TrainingFormulaInput.repStep => l10n.seriesFormulaRepStep,
        TrainingFormulaInput.fewerReps => l10n.seriesFormulaRepDecrease,
        TrainingFormulaInput.waveSize => l10n.seriesFormulaWaveSize,
        TrainingFormulaInput.waves => l10n.seriesFormulaWaves,
        TrainingFormulaInput.blocks => l10n.seriesFormulaBlocks,
        TrainingFormulaInput.blockSize => l10n.seriesFormulaBlockSize,
        TrainingFormulaInput.dropBlockReps => l10n.seriesFormulaDropBlockReps,
        TrainingFormulaInput.minutes => l10n.methodSettingTotalMinutes,
      };
}
