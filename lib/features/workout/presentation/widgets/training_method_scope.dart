import 'package:flutter/widgets.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

class TrainingMethodScope extends InheritedWidget {
  const TrainingMethodScope({
    super.key,
    required this.load,
    this.saveForCurrentTrainer,
    required super.child,
  });

  final LoadTrainingMethods load;
  final SaveTrainingMethod? Function()? saveForCurrentTrainer;

  static TrainingMethodScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TrainingMethodScope>();

  @override
  bool updateShouldNotify(TrainingMethodScope oldWidget) =>
      load != oldWidget.load ||
      saveForCurrentTrainer != oldWidget.saveForCurrentTrainer;
}
