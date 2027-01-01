import 'workout_day_plan.dart';

class Workout {
  const Workout({
    required this.routineId,
    required this.userId,
    required this.name,
    required this.status,
    this.startDate,
    this.endDate,
    this.durationWeeks,
    this.isCurrentMonthPlan,
    this.notes,
    this.days,
    this.callerId,
    this.version,
  });

  final String routineId;
  final String userId;
  final String name;
  final String status;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? durationWeeks;
  final bool? isCurrentMonthPlan;
  final String? notes;
  final List<WorkoutDayPlan>? days;
  final String? callerId;
  final int? version;

  Workout copyWith({List<WorkoutDayPlan>? days}) => Workout(
    routineId: routineId,
    userId: userId,
    name: name,
    status: status,
    startDate: startDate,
    endDate: endDate,
    durationWeeks: durationWeeks,
    isCurrentMonthPlan: isCurrentMonthPlan,
    notes: notes,
    days: days ?? this.days,
    callerId: callerId,
    version: version,
  );
}
