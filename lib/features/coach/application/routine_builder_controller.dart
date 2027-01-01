import 'package:flutter/foundation.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../workout/domain/workout_exercise_metadata.dart';
import '../domain/routine_builder_models.dart';

class RoutineBuilderController extends ChangeNotifier {
  RoutineBuilderController({RoutineDraft? initialDraft})
    : _draft =
          initialDraft ??
          const RoutineDraft(
            name: '',
            durationWeeks: 8,
            days: [RoutineDayDraft(day: WorkoutDay.monday, exercises: [])],
          );

  RoutineDraft _draft;
  int _selectedDayIndex = 0;

  RoutineDraft get draft => _draft;
  int get selectedDayIndex => _selectedDayIndex;
  RoutineDayDraft get selectedDay => _draft.days[_selectedDayIndex];
  List<WorkoutDay> get availableDays => WorkoutDay.values
      .where((day) => !_draft.days.any((scheduled) => scheduled.day == day))
      .toList(growable: false);

  void applyExerciseNames(Map<String, WorkoutExerciseMetadata> metadata) {
    if (metadata.isEmpty) return;
    _replaceDraft(
      days: [
        for (final day in _draft.days)
          day.copyWith(
            exercises: [
              for (final exercise in day.exercises)
                exercise.copyWith(
                  name: metadata.nameFor(
                    exercise.exerciseId,
                    current: exercise.name,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  void updateRoutineName(String value) {
    _replaceDraft(name: value);
  }

  void updateDurationWeeks(String value) {
    _replaceDraft(durationWeeks: int.tryParse(value) ?? 0);
  }

  void selectDay(int index) {
    if (index < 0 || index >= _draft.days.length) return;
    _selectedDayIndex = index;
    notifyListeners();
  }

  void addDay(WorkoutDay day) {
    if (_draft.days.any((item) => item.day == day)) return;
    final days = [
      ..._draft.days,
      RoutineDayDraft(day: day, exercises: const []),
    ]..sort((left, right) => left.day.index.compareTo(right.day.index));
    _replaceDraft(days: days);
    _selectedDayIndex = days.indexWhere((item) => item.day == day);
    notifyListeners();
  }

  void removeSelectedDay() {
    if (_draft.days.length == 1) return;
    final days = [..._draft.days]..removeAt(_selectedDayIndex);
    _selectedDayIndex = _selectedDayIndex.clamp(0, days.length - 1);
    _replaceDraft(days: days);
  }

  bool addExerciseFromCatalog(ExerciseCatalogItem item, String languageCode) {
    return addExercisesFromCatalog([item], languageCode) == 1;
  }

  int addExercisesFromCatalog(
    Iterable<ExerciseCatalogItem> items,
    String languageCode,
  ) {
    final exerciseIds = selectedDay.exercises
        .map((exercise) => exercise.exerciseId)
        .toSet();
    final additions = <RoutineExerciseDraft>[];

    for (final item in items) {
      if (!exerciseIds.add(item.exerciseId)) continue;
      additions.add(
        RoutineExerciseDraft(
          exerciseId: item.exerciseId,
          name: item.name.resolve(languageCode),
          focus: item.primaryMuscles.isEmpty ? '' : item.primaryMuscles.first,
          sets: 3,
          reps: 10,
          restSeconds: 60,
        ),
      );
    }

    if (additions.isEmpty) return 0;
    _replaceSelectedDay(
      selectedDay.copyWith(exercises: [...selectedDay.exercises, ...additions]),
    );
    return additions.length;
  }

  void deleteExercise(String exerciseId) {
    _replaceSelectedDay(
      selectedDay.copyWith(
        exercises: selectedDay.exercises
            .where((exercise) => exercise.exerciseId != exerciseId)
            .map(
              (exercise) => exercise.copyWith(
                methodSettings: exercise.methodSettings
                    .where(
                      (setting) =>
                          !workoutMethodExerciseKeys.contains(setting.key) ||
                          !setting.values.contains(exerciseId),
                    )
                    .toList(growable: false),
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  void moveExercise(int from, int to) {
    final exercises = [...selectedDay.exercises];
    if (from < 0 ||
        from >= exercises.length ||
        to < 0 ||
        to >= exercises.length) {
      return;
    }
    final item = exercises.removeAt(from);
    exercises.insert(to, item);
    _replaceSelectedDay(selectedDay.copyWith(exercises: exercises));
  }

  void updateExercise(
    String exerciseId, {
    int? sets,
    int? reps,
    int? restSeconds,
    String? notes,
    List<WorkoutSetTarget>? seriesTargets,
    List<WorkoutMethodSetting>? methodSettings,
  }) {
    final exercises = selectedDay.exercises
        .map(
          (exercise) => exercise.exerciseId == exerciseId
              ? exercise.copyWith(
                  sets: sets,
                  reps: reps,
                  restSeconds: restSeconds,
                  notes: notes,
                  seriesTargets: seriesTargets,
                  methodSettings: methodSettings,
                )
              : exercise,
        )
        .toList(growable: false);
    _replaceSelectedDay(selectedDay.copyWith(exercises: exercises));
  }

  void setTrainingMethod(String exerciseId, String? methodId) {
    final exercises = selectedDay.exercises
        .map((exercise) {
          return exercise.exerciseId == exerciseId
              ? exercise.copyWith(
                  trainingMethodId: methodId,
                  clearTrainingMethod: methodId == null,
                  methodSettings: methodId == exercise.trainingMethodId
                      ? null
                      : const [],
                )
              : exercise;
        })
        .toList(growable: false);
    _replaceSelectedDay(selectedDay.copyWith(exercises: exercises));
  }

  void _replaceSelectedDay(RoutineDayDraft updatedDay) {
    final days = [..._draft.days];
    days[_selectedDayIndex] = updatedDay;
    _replaceDraft(days: days);
  }

  void _replaceDraft({
    String? name,
    int? durationWeeks,
    List<RoutineDayDraft>? days,
  }) {
    _draft = RoutineDraft(
      name: name ?? _draft.name,
      durationWeeks: durationWeeks ?? _draft.durationWeeks,
      days: days ?? _draft.days,
    );
    notifyListeners();
  }
}
