import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/routine_builder_models.dart';

String routineSaveErrorMessage(AppLocalizations l10n, WorkoutException error) =>
    switch (error.code) {
      WorkoutErrorCode.invalidInput => _invalidInputMessage(
        l10n,
        error.message,
      ),
      WorkoutErrorCode.unauthorized => l10n.routineAssignmentAuth,
      WorkoutErrorCode.forbidden => l10n.routineAssignmentForbidden,
      WorkoutErrorCode.conflict =>
        _missingExercise.hasMatch(error.message ?? '')
            ? l10n.routineExerciseUnavailable
            : l10n.routineAssignmentConflict,
      WorkoutErrorCode.quotaExceeded => l10n.routineAssignmentQuota,
      WorkoutErrorCode.timeout ||
      WorkoutErrorCode.network ||
      WorkoutErrorCode.unavailable => l10n.routineAssignmentNetwork,
      _ => l10n.routineAssignmentError,
    };

final _planDayLimit = RegExp(
  r'^Tu plan permite hasta (\d+) días por semana en cada rutina\.$',
);
final _missingExercise = RegExp(r"^Exercise '.+' not found$");

String _invalidInputMessage(AppLocalizations l10n, String? message) {
  final limit = _planDayLimit.firstMatch(message ?? '')?.group(1);
  if (limit != null) return l10n.routinePlanDayLimit(int.parse(limit));

  return switch (message) {
    'Workout name is required' => l10n.createRoutineNameRequired,
    'Workout duration must be between 4 and 52 weeks' =>
      l10n.createRoutineDurationRange(
        RoutineDraft.minimumDurationWeeks,
        RoutineDraft.maximumDurationWeeks,
      ),
    'The workout must contain a start date' => l10n.routineStartDateRequired,
    'The weekly routine must contain between 1 and 7 days' ||
    'Every workout day must contain a scheduled day' =>
      l10n.routineTrainingDayRequired,
    'At least one exercise must be included for the scheduled day' =>
      l10n.routineExercisePerDayRequired,
    'Each scheduled day can contain up to 30 exercises' =>
      l10n.routineExercisePerDayMaximum(WorkoutDayPlan.maximumExercises),
    'Every exercise must contain an exercise ID' =>
      l10n.routineExerciseUnavailable,
    'Workout start date cannot be in the past' ||
    'The new start date cannot be in the past' => l10n.routineStartDateInPast,
    'Invalid training method' => l10n.routineSelectedMethodUnavailable,
    'Invalid training method settings' ||
    'Invalid training method setting' ||
    'Training method settings require a global method' ||
    'Linked exercises must be distinct exercises from the same workout day' =>
      l10n.routineSelectedMethodSettingsInvalid,
    'Set targets must match the number of sets' ||
    'Invalid repetitions or load in a set target' ||
    'Wave numbers must start at 1 and be consecutive' =>
      l10n.routineSetTargetsInvalid,
    _ => l10n.routineAssignmentInvalid,
  };
}
