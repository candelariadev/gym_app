import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/routine_muscle_summary.dart';
import '../../domain/workout_exercise_metadata.dart';

/// Shows which muscles a routine trains. The day list stays with the caller,
/// so the routine can still be read when the catalog is unavailable.
class RoutineMusclePreview extends StatefulWidget {
  const RoutineMusclePreview({
    super.key,
    required this.days,
    required this.metadata,
    required this.loading,
    required this.onRetry,
  });

  final List<WorkoutDayPlan> days;
  final Map<String, WorkoutExerciseMetadata> metadata;
  final bool loading;
  final VoidCallback onRetry;

  @override
  State<RoutineMusclePreview> createState() => _RoutineMusclePreviewState();
}

class _RoutineMusclePreviewState extends State<RoutineMusclePreview> {
  RoutineMuscle? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (widget.days.every((day) => day.exercises.isEmpty)) {
      return const SizedBox.shrink();
    }
    final summary = RoutineMuscleSummary.of(widget.days, widget.metadata);
    final muscles = summary.exercises.keys.toList(growable: false);
    if (muscles.isEmpty) {
      if (widget.loading) {
        return GymStatusMessage(label: l10n.routineMusclesLoading, busy: true);
      }
      return summary.missing > 0
          ? _notice(l10n.routineMusclesUnavailable, l10n, retry: true)
          : _notice(l10n.routineMusclesUnclassified, l10n);
    }

    final selected = muscles.contains(_selected) ? _selected! : muscles.first;
    final left = summary.missing + summary.unclassified;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.routineMusclesSubtitle, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.small),
        Center(
          child: GymMuscleMap(
            sets: {
              for (final muscle in muscles)
                _region(muscle): summary.setsFor(muscle),
            },
            selected: _region(selected),
            onSelected: (region) => _select(
              muscles.firstWhere((muscle) => _region(muscle) == region),
            ),
            frontLabel: l10n.routineMusclesFront,
            backLabel: l10n.routineMusclesBack,
            legendLabels: [
              l10n.routineMusclesRange(1, GymMuscleMap.mediumFrom - 1),
              l10n.routineMusclesRange(
                GymMuscleMap.mediumFrom,
                GymMuscleMap.highFrom - 1,
              ),
              l10n.routineMusclesRangeFrom(GymMuscleMap.highFrom),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
            final columns = constraints.maxWidth / scale >= 300 ? 2 : 1;
            final width =
                (constraints.maxWidth - AppSpacing.xSmall * (columns - 1)) /
                columns;
            return Wrap(
              spacing: AppSpacing.xSmall,
              runSpacing: AppSpacing.xSmall,
              children: [
                for (final muscle in muscles)
                  SizedBox(
                    width: width,
                    child: GymValueChoice(
                      label: l10n.routineCalcMuscle(muscle.name),
                      value: '${summary.setsFor(muscle)}',
                      selected: muscle == selected,
                      onPressed: () => _select(muscle),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.medium),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.routineMuscleSets(
              l10n.routineCalcMuscle(selected.name),
              summary.setsFor(selected),
            ),
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        for (final item in summary.exercises[selected]!)
          _ExerciseRow(item: item),
        if (widget.loading) ...[
          const SizedBox(height: AppSpacing.small),
          GymStatusMessage(label: l10n.routineMusclesLoading, busy: true),
        ] else if (left > 0) ...[
          const SizedBox(height: AppSpacing.small),
          _notice(
            l10n.routineMusclesPartial(left),
            l10n,
            retry: summary.missing > 0,
          ),
        ],
      ],
    );
  }

  void _select(RoutineMuscle muscle) => setState(() => _selected = muscle);

  Widget _notice(String label, AppLocalizations l10n, {bool retry = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          if (retry)
            TextButton.icon(
              onPressed: widget.onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.exerciseRetry),
            ),
        ],
      );

  static GymMuscle _region(RoutineMuscle muscle) => switch (muscle) {
    RoutineMuscle.back => GymMuscle.back,
    RoutineMuscle.quads => GymMuscle.quads,
    RoutineMuscle.shoulders => GymMuscle.shoulders,
    RoutineMuscle.chest => GymMuscle.chest,
    RoutineMuscle.hamstrings => GymMuscle.hamstrings,
    RoutineMuscle.glutes => GymMuscle.glutes,
    RoutineMuscle.calves => GymMuscle.calves,
    RoutineMuscle.triceps => GymMuscle.triceps,
    RoutineMuscle.biceps => GymMuscle.biceps,
    RoutineMuscle.abs => GymMuscle.abs,
    RoutineMuscle.traps => GymMuscle.traps,
    RoutineMuscle.forearms => GymMuscle.forearms,
    RoutineMuscle.adductors => GymMuscle.adductors,
    RoutineMuscle.abductors => GymMuscle.abductors,
    RoutineMuscle.neck => GymMuscle.neck,
  };
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.item});

  final RoutineMuscleExercise item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercise = item.exercise;
    final day = DateFormat.EEEE(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(DateTime(2024, 1, 1 + item.day.index));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: theme.textTheme.titleMedium),
                Text(
                  toBeginningOfSentenceCase(day),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Text(
            '${exercise.sets} × ${WorkoutSetTarget.repetitionRange(exercise.seriesTargets, exercise.reps)}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
