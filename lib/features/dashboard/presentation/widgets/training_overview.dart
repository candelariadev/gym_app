import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../workout/application/my_workouts_controller.dart';

class TrainingOverview extends StatelessWidget {
  const TrainingOverview({
    super.key,
    required this.today,
    required this.completedDays,
    required this.loading,
    required this.item,
    required this.onOpen,
  });

  final DateTime today;
  final List<DateTime> completedDays;
  final bool loading;
  final AdvisedWorkoutItem? item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final weekday = DateFormat.E(locale);
    final fullDate = DateFormat.yMMMMEEEEd(locale);
    final days = List.generate(
      7,
      (index) => DateTime(today.year, today.month, today.day - 6 + index),
    );
    final recorded = completedDays.map(DateUtils.dateOnly).toSet();
    final current = item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GymSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.recentTrainingWeek,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (loading)
                const LinearProgressIndicator()
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final day in days)
                      Expanded(
                        child: Semantics(
                          label:
                              '${fullDate.format(day)}, ${recorded.contains(day) ? l10n.activityDayCompleted : l10n.activityDayEmpty}',
                          child: ExcludeSemantics(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    height: 38,
                                    width: 46,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: recorded.contains(day)
                                          ? colors.primary
                                          : colors.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: day == days.last
                                            ? colors.primary
                                            : colors.outlineVariant,
                                      ),
                                    ),
                                    child: Icon(
                                      recorded.contains(day)
                                          ? Icons.fitness_center_rounded
                                          : Icons.remove_rounded,
                                      size: 17,
                                      color: recorded.contains(day)
                                          ? colors.onPrimary
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      weekday.format(day),
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ),
                                  Text(
                                    '${day.day}',
                                    style: theme.textTheme.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: colors.secondaryContainer,
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color.alphaBlend(
                    colors.primaryFixed.withValues(alpha: .13),
                    colors.secondaryContainer,
                  ),
                  colors.secondaryContainer,
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.fitness_center_rounded,
                        size: 18,
                        color: colors.onSecondaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.trainNavigation.toUpperCase(),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSecondaryContainer,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    current?.workout.name ?? l10n.todayRoutineTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    current?.todayPlan != null && !current!.hasActiveSession
                        ? l10n.routineDayExerciseCount(
                            current.todayPlan!.exercises.length,
                          )
                        : l10n.todayWorkoutActionDescription,
                    style: TextStyle(color: colors.onSecondaryContainer),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: onOpen,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: colors.primaryFixed,
                      foregroundColor: colors.onPrimaryFixed,
                      textStyle: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(l10n.todayWorkoutAction),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
