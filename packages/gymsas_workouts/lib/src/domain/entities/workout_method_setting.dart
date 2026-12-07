/// A prescribed technique parameter attached to an exercise, with ordered values.
class WorkoutMethodSetting {
  const WorkoutMethodSetting(this.key, this.values);

  final String key;
  final List<String> values;
}

/// Exercise references are always resolved within the prescribed workout day.
const workoutMethodExerciseKeys = {
  'nextExercise',
  'thirdExercise',
  'lengthenedExercise',
  'shortenedExercise',
};
