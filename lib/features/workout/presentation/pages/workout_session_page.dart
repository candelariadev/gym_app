import 'package:flutter/material.dart';
import '../widgets/training_method_caption.dart';
import '../widgets/method_prescription_summary.dart';

import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart'
    show WorkoutSet, WorkoutSetTarget, WorkoutWallpaperAccess;
import 'package:intl/intl.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/presentation/widgets/exercise_youtube_player.dart';
import '../../../../core/branding/tenant_branding_controller.dart';
import '../../application/workout_session_store.dart';
import '../../domain/workout_exercise_metadata.dart';
import '../../domain/workout_session_data.dart';
import '../../domain/workout_share_summary.dart';
import 'workout_wallpaper_page.dart';

typedef WorkoutSessionAction = Future<bool> Function(String sessionId);

class WorkoutSessionPage extends StatefulWidget {
  const WorkoutSessionPage({
    super.key,
    required this.store,
    required this.onPauseSession,
    required this.onFinishSession,
    this.finishOnOpen = false,
    this.wallpaperAccess,
  });

  final WorkoutSessionStore store;
  final WorkoutSessionAction onPauseSession;
  final WorkoutSessionAction onFinishSession;
  final bool finishOnOpen;
  final WorkoutWallpaperAccess? wallpaperAccess;

  static const routeName = '/workout-session';

  @override
  State<WorkoutSessionPage> createState() => _WorkoutSessionPageState();
}

class _WorkoutSessionPageState extends State<WorkoutSessionPage> {
  final Map<int, GlobalKey> _exerciseKeys = <int, GlobalKey>{};
  bool _isSessionActionRunning = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    if (widget.finishOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _confirmAndFinishSession();
      });
    }
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final l10n = AppLocalizations.of(context);

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final session = store.session;

        if (session.totalExercises <= 0) {
          return GymScrollablePage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GymBrandedHeader(
                  title: TenantBrandingScope.of(context).brandName,
                  onBack: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: AppSpacing.xLarge),
                Icon(
                  Icons.fitness_center_outlined,
                  size: 42,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: AppSpacing.medium),
                Text(l10n.myAssignedRoutinesEmpty, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.medium),
                Text(
                  l10n.workoutSessionEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          );
        }

        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final completedSets = store.completedSetsCount;
        final totalSets = store.totalSetsCount;

        return PopScope(
          canPop: _allowPop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _leaveSession();
          },
          child: AbsorbPointer(
            absorbing: _isSessionActionRunning,
            child: GymScrollablePage(
              bottomNavigationBar: GymSessionActionBar(
                statusText: store.saveFailed
                    ? l10n.progressSaveError
                    : store.isSaving
                    ? l10n.progressSaving
                    : store.areAllSetsCompleted
                    ? l10n.sessionActionsReady
                    : !store.hasCompletedSets
                    ? l10n.sessionActionsNoProgress
                    : l10n.sessionActionsIncomplete(completedSets, totalSets),
                pauseLabel: l10n.pauseSessionAction,
                finishLabel: l10n.finishWorkoutAction,
                canPause:
                    session.sessionId.isNotEmpty &&
                    (session.status == 'IN_PROGRESS' ||
                        session.status == 'PAUSED'),
                canFinish: session.sessionId.isNotEmpty && store.canFinish,
                isLoading: _isSessionActionRunning,
                onPause: _pauseSession,
                onFinish: _confirmAndFinishSession,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GymBrandedHeader(
                    title: TenantBrandingScope.of(context).brandName,
                    onBack: _leaveSession,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  GymSurface(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.dayTitle ?? l10n.workoutDayFallback,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          session.routineName.isEmpty
                              ? l10n.todayRoutineTitle
                              : session.routineName,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _SessionElapsedTimer(
                          label: l10n.sessionDurationLabel,
                          formattedTime: _formatTime(
                            store.elapsedSessionDuration.inSeconds,
                          ),
                        ),
                        const SizedBox(height: 16),
                        LinearProgressIndicator(
                          value: totalSets == 0 ? 0 : completedSets / totalSets,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                          semanticsLabel: l10n.progressSets,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.setsProgressCount(completedSets, totalSets),
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  ...List.generate(session.exercises.length, (exerciseIndex) {
                    final exercise = session.exercises[exerciseIndex];
                    final seriesCompleted = store.seriesFor(exerciseIndex);
                    final checkedSeries = seriesCompleted
                        .where((isCompleted) => isCompleted)
                        .length;
                    final canContinue =
                        exercise.seriesCount > 0 &&
                        checkedSeries == exercise.seriesCount;
                    final isCompleted = store.isExerciseCompleted(
                      exerciseIndex,
                    );

                    return Container(
                      key: _exerciseKeys.putIfAbsent(
                        exerciseIndex,
                        GlobalKey.new,
                      ),
                      padding: EdgeInsets.only(
                        bottom: exerciseIndex == session.exercises.length - 1
                            ? 0
                            : AppSpacing.xLarge,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (exercise.imageUrls.isNotEmpty ||
                              youtubeVideoId(
                                    exercise.metadata?.youtubeUrl ?? '',
                                  ) !=
                                  null) ...[
                            ExerciseYoutubeInlinePlayerCard(
                              primaryColor: colorScheme.primary,
                              fallbackImageUrls: exercise.imageUrls,
                              youtubeUrl: exercise.metadata?.youtubeUrl,
                              actionKey: ValueKey(
                                'exercise-video-${exercise.exerciseId ?? exerciseIndex}',
                              ),
                            ),
                            const SizedBox(height: AppSpacing.medium),
                          ],
                          _WorkoutExerciseCard(
                            order: exercise.order,
                            totalExercises: session.totalExercises,
                            exercise: exercise,
                            exerciseNames: {
                              for (final item in session.exercises)
                                ?item.exerciseId: item.name,
                            },
                            seriesCompleted: seriesCompleted,
                            seriesWeights: store.weightsFor(exerciseIndex),
                            chainWeights: store.chainWeightsFor(exerciseIndex),
                            onChainWeightChanged: (index, raw) =>
                                store.setSeriesChainWeight(
                                  exerciseIndex,
                                  index,
                                  raw,
                                ),
                            onUseTarget: (index, target) => store.useSetTarget(
                              exerciseIndex,
                              index,
                              target,
                            ),
                            seriesRepetitions: store.repetitionsFor(
                              exerciseIndex,
                            ),
                            onUsePrevious: (seriesIndex) => store
                                .usePreviousSet(exerciseIndex, seriesIndex),
                            onSeriesTap: (seriesIndex) {
                              if (!store.toggleSeries(
                                exerciseIndex,
                                seriesIndex,
                              )) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.progressInvalidSet),
                                  ),
                                );
                                return;
                              }
                              if (store.seriesFor(exerciseIndex)[seriesIndex]) {
                                store.startRestTimer(
                                  seconds: exercise.plannedRestSeconds,
                                );
                              }
                            },
                            onWeightChanged: (seriesIndex, raw) =>
                                store.setSeriesWeight(
                                  exerciseIndex,
                                  seriesIndex,
                                  raw,
                                ),
                            onRepetitionsChanged: (seriesIndex, raw) =>
                                store.setSeriesRepetitions(
                                  exerciseIndex,
                                  seriesIndex,
                                  raw,
                                ),
                            completionLabel: l10n.completeSetAction,
                            completedLabel: l10n.setCompletedStatus,
                            weightLabel: l10n.weightLabel,
                            repetitionsLabel: l10n.repsLabel,
                            canContinue: canContinue,
                            isCompleted: isCompleted,
                            onComplete: () {
                              store.completeExercise(exerciseIndex);
                              _scrollToExercise(exerciseIndex + 1);
                            },
                          ),
                          if (_hasAdditionalMetadata(exercise)) ...[
                            const SizedBox(height: AppSpacing.medium),
                            _WorkoutExerciseMetadataCard(
                              metadata: exercise.metadata!,
                            ),
                          ],
                          if (store.remainingRestSeconds > 0 &&
                              store.activeExerciseIndex == exerciseIndex) ...[
                            const SizedBox(height: AppSpacing.medium),
                            _RestTimerCard(
                              formattedTime: _formatTime(
                                store.remainingRestSeconds,
                              ),
                              onSkip: store.skipRest,
                            ),
                          ],
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _scrollToExercise(int exerciseIndex) {
    final key = _exerciseKeys[exerciseIndex];
    if (key == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = key.currentContext;
      if (!mounted || targetContext == null) return;
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: 0.08,
      );
    });
  }

  Future<void> _leaveSession() async {
    if (_isSessionActionRunning) return;
    setState(() => _isSessionActionRunning = true);
    try {
      await widget.store.flushPerformance();
      if (!mounted) return;
      setState(() {
        _allowPop = true;
        _isSessionActionRunning = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
    } on Object {
      if (!mounted) return;
      setState(() => _isSessionActionRunning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).progressSaveError)),
      );
    }
  }

  Future<void> _pauseSession() async {
    await _runSessionAction(widget.onPauseSession);
  }

  Future<void> _confirmAndFinishSession() async {
    final l10n = AppLocalizations.of(context);
    final store = widget.store;
    if (!store.canFinish) return;
    final isPartial = !store.areAllSetsCompleted;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isPartial
              ? l10n.finishPartialWorkoutConfirmationTitle
              : l10n.finishWorkoutConfirmationTitle,
        ),
        content: Text(
          isPartial
              ? l10n.finishPartialWorkoutConfirmationDescription(
                  store.completedSetsCount,
                  store.remainingSetsCount,
                  store.totalSetsCount,
                )
              : l10n.finishWorkoutConfirmationDescription,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              isPartial ? l10n.continueWorkoutAction : l10n.commonCancel,
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              isPartial
                  ? l10n.finishPartialWorkoutAction
                  : l10n.finishWorkoutAction,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runSessionAction(
      widget.onFinishSession,
      summary: store.shareSummary(DateTime.now()),
    );
  }

  Future<void> _runSessionAction(
    WorkoutSessionAction action, {
    WorkoutShareSummary? summary,
  }) async {
    if (_isSessionActionRunning) return;
    final sessionId = widget.store.session.sessionId;
    if (sessionId.isEmpty) return;

    setState(() => _isSessionActionRunning = true);
    var succeeded = false;
    try {
      succeeded = await action(sessionId);
    } on Object {
      // The session remains open so the user can retry after a save failure.
    }
    if (!mounted) return;
    if (succeeded && summary != null) {
      final branding = TenantBrandingScope.of(context);
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(
          builder: (_) => WorkoutWallpaperPage(
            summary: summary,
            justCompleted: true,
            branding: branding,
            sessionId: sessionId,
            access: widget.wallpaperAccess,
          ),
        ),
      );
      return;
    }
    setState(() => _isSessionActionRunning = false);

    if (succeeded) {
      setState(() => _allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.store.saveFailed
              ? AppLocalizations.of(context).progressSaveError
              : AppLocalizations.of(context).errorUnexpected,
        ),
      ),
    );
  }

  bool _hasAdditionalMetadata(WorkoutExercise exercise) {
    final metadata = exercise.metadata;
    if (metadata == null) return false;
    return (metadata.force?.isNotEmpty == true) ||
        (metadata.level?.isNotEmpty == true) ||
        (metadata.mechanic?.isNotEmpty == true) ||
        (metadata.equipment?.isNotEmpty == true) ||
        (metadata.category?.isNotEmpty == true) ||
        metadata.primaryMuscles.isNotEmpty ||
        metadata.secondaryMuscles.isNotEmpty ||
        metadata.instructions.isNotEmpty ||
        (metadata.notes?.isNotEmpty == true);
  }
}

class _WorkoutExerciseCard extends StatelessWidget {
  const _WorkoutExerciseCard({
    required this.order,
    required this.totalExercises,
    required this.exercise,
    required this.exerciseNames,
    required this.seriesCompleted,
    required this.seriesWeights,
    required this.chainWeights,
    required this.onChainWeightChanged,
    required this.onUseTarget,
    required this.seriesRepetitions,
    required this.onUsePrevious,
    required this.onSeriesTap,
    required this.onWeightChanged,
    required this.onRepetitionsChanged,
    required this.completionLabel,
    required this.completedLabel,
    required this.weightLabel,
    required this.repetitionsLabel,
    required this.canContinue,
    required this.isCompleted,
    required this.onComplete,
  });

  final int order;
  final int totalExercises;
  final WorkoutExercise exercise;
  final Map<String, String> exerciseNames;
  final List<bool> seriesCompleted;
  final List<double?> seriesWeights;
  final List<double?> chainWeights;
  final void Function(int seriesIndex, String value) onChainWeightChanged;
  final void Function(int seriesIndex, WorkoutSetTarget target) onUseTarget;
  final List<int?> seriesRepetitions;
  final ValueChanged<int> onUsePrevious;
  final ValueChanged<int> onSeriesTap;
  final void Function(int seriesIndex, String value) onWeightChanged;
  final void Function(int seriesIndex, String value) onRepetitionsChanged;
  final String completionLabel;
  final String completedLabel;
  final String weightLabel;
  final String repetitionsLabel;
  final bool canContinue;
  final bool isCompleted;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return GymSurface(
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Text(
                  '$order',
                  semanticsLabel: l10n.exercisePosition(order, totalExercises),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  exercise.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (isCompleted)
                Icon(
                  Icons.check_circle,
                  color: theme.colorScheme.primary,
                  semanticLabel: completedLabel,
                ),
            ],
          ),
          if (exercise.trainingMethodId case final methodId?) ...[
            const SizedBox(height: AppSpacing.small),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TrainingMethodCaption(methodId: methodId),
            ),
          ],
          if (exercise.methodSettings.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.small),
            MethodPrescriptionSummary(
              methodId: exercise.trainingMethodId,
              settings: exercise.methodSettings,
              exerciseNames: exerciseNames,
            ),
          ],
          if (exercise.focus != null && exercise.focus!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.small),
            Text(
              exercise.focus!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.large),
          Row(
            children: [
              Expanded(
                child: _WorkoutStat(
                  value: '${exercise.seriesCount}',
                  label: l10n.setsLabel,
                ),
              ),
              Container(
                width: 1,
                height: 34,
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              Expanded(
                child: _WorkoutStat(
                  value: exercise.repetitionRange,
                  label: l10n.repsLabel,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.large),
          ...List.generate(seriesCompleted.length, (index) {
            final targets = exercise.seriesTargets;
            final target = index < targets.length ? targets[index] : null;
            final wave = target?.waveNumber;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wave != null &&
                    (index == 0 || targets[index - 1].waveNumber != wave))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xSmall),
                    child: Text(
                      l10n.seriesWaveLabel(wave),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(
                    bottom: index == seriesCompleted.length - 1
                        ? 0
                        : AppSpacing.small,
                  ),
                  child: _SeriesTile(
                    label: l10n.setLabel(index + 1),
                    isCompleted: seriesCompleted[index],
                    isLocked: false,
                    weight: index < seriesWeights.length
                        ? seriesWeights[index]
                        : null,
                    repetitions: index < seriesRepetitions.length
                        ? seriesRepetitions[index]
                        : null,
                    previousSet: exercise.previousSets[index + 1],
                    target: target,
                    showChains: exercise.usesChains,
                    chainWeight: index < chainWeights.length
                        ? chainWeights[index]
                        : null,
                    onUseTarget: target == null
                        ? null
                        : () => onUseTarget(index, target),
                    onChainWeightChanged: (value) =>
                        onChainWeightChanged(index, value),
                    onUsePrevious: () => onUsePrevious(index),
                    onTap: () => onSeriesTap(index),
                    onWeightChanged: (value) => onWeightChanged(index, value),
                    onRepetitionsChanged: (value) =>
                        onRepetitionsChanged(index, value),
                    completionLabel: completionLabel,
                    completedLabel: completedLabel,
                    weightLabel: weightLabel,
                    repetitionsLabel: repetitionsLabel,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: AppSpacing.large),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: canContinue && !isCompleted ? onComplete : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: canContinue && !isCompleted
                    ? null
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                foregroundColor: canContinue && !isCompleted
                    ? null
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              child: Text(
                isCompleted ? l10n.completedStatus : l10n.completeAndContinue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutExerciseMetadataCard extends StatelessWidget {
  const _WorkoutExerciseMetadataCard({required this.metadata});

  final WorkoutExerciseMetadata metadata;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final tags = <String>[
      if (metadata.force?.isNotEmpty == true)
        l10n.exerciseForceMetadata(metadata.force!),
      if (metadata.level?.isNotEmpty == true)
        l10n.exerciseLevelMetadata(metadata.level!),
      if (metadata.mechanic?.isNotEmpty == true)
        l10n.exerciseMechanicMetadata(metadata.mechanic!),
      if (metadata.equipment?.isNotEmpty == true)
        l10n.exerciseEquipmentMetadata(metadata.equipment!),
      if (metadata.category?.isNotEmpty == true)
        l10n.exerciseCategoryMetadata(metadata.category!),
      if (metadata.primaryMuscles.isNotEmpty)
        l10n.exercisePrimaryMusclesMetadata(metadata.primaryMuscles.join(', ')),
      if (metadata.secondaryMuscles.isNotEmpty)
        l10n.exerciseSecondaryMusclesMetadata(
          metadata.secondaryMuscles.join(', '),
        ),
    ];

    return GymSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.exerciseDetailsTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          if (tags.isNotEmpty) ...[
            Wrap(
              spacing: AppSpacing.small,
              runSpacing: AppSpacing.xSmall,
              children: tags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: Text(
                        tag,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.small),
          ],
          if (metadata.instructions.isNotEmpty) ...[
            Text(
              l10n.exerciseInstructionsTitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xSmall),
            ...metadata.instructions.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $line'),
              ),
            ),
            const SizedBox(height: AppSpacing.small),
          ],
          if (metadata.notes != null && metadata.notes!.isNotEmpty)
            Text(metadata.notes!),
        ],
      ),
    );
  }
}

class _RestTimerCard extends StatelessWidget {
  const _RestTimerCard({required this.formattedTime, required this.onSkip});

  final String formattedTime;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GymSurface(
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              Icons.timer_outlined,
              color: Theme.of(context).colorScheme.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            l10n.restBetweenSets,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            formattedTime,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontSize: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xSmall),
          Text(
            l10n.restBlockedMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.small),
          TextButton(onPressed: onSkip, child: Text(l10n.skipRestLabel)),
        ],
      ),
    );
  }
}

class _SessionElapsedTimer extends StatelessWidget {
  const _SessionElapsedTimer({
    required this.label,
    required this.formattedTime,
  });

  final String label;
  final String formattedTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label $formattedTime',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Text(
              '$label · $formattedTime',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeriesTile extends StatefulWidget {
  const _SeriesTile({
    required this.label,
    required this.isCompleted,
    required this.isLocked,
    required this.weight,
    required this.repetitions,
    required this.previousSet,
    required this.target,
    required this.showChains,
    required this.chainWeight,
    required this.onUseTarget,
    required this.onChainWeightChanged,
    required this.onUsePrevious,
    required this.onTap,
    required this.onWeightChanged,
    required this.onRepetitionsChanged,
    required this.completionLabel,
    required this.completedLabel,
    required this.weightLabel,
    required this.repetitionsLabel,
  });

  final String label;
  final bool isCompleted;
  final bool isLocked;
  final double? weight;
  final int? repetitions;
  final WorkoutSet? previousSet;
  final WorkoutSetTarget? target;
  final bool showChains;
  final double? chainWeight;
  final VoidCallback? onUseTarget;
  final ValueChanged<String> onChainWeightChanged;
  final VoidCallback onUsePrevious;
  final VoidCallback onTap;
  final ValueChanged<String> onWeightChanged;
  final ValueChanged<String> onRepetitionsChanged;
  final String completionLabel;
  final String completedLabel;
  final String weightLabel;
  final String repetitionsLabel;

  @override
  State<_SeriesTile> createState() => _SeriesTileState();
}

class _SeriesTileState extends State<_SeriesTile> {
  late final TextEditingController _weightController;
  late final TextEditingController _chainWeightController;

  bool get _invalidChainWeight {
    final raw = _chainWeightController.text.trim();
    final value = double.tryParse(raw.replaceAll(',', '.'));
    return raw.isNotEmpty &&
        (value == null || !value.isFinite || value < 0 || value > 10000);
  }

  late final TextEditingController _repetitionsController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(
      text: widget.weight == null ? '' : _formatWeight(widget.weight!),
    );
    _chainWeightController = TextEditingController(
      text: widget.chainWeight == null
          ? ''
          : _formatWeight(widget.chainWeight!),
    );
    _repetitionsController = TextEditingController(
      text: widget.repetitions == null ? '' : widget.repetitions.toString(),
    );
  }

  @override
  void dispose() {
    _weightController.dispose();
    _chainWeightController.dispose();
    _repetitionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final previous = widget.previousSet;
    final previousWeight = previous?.weightKg;
    final previousReps = previous?.reps;
    final previousChains = previous?.chainWeightKg;
    final numberFormat = NumberFormat.decimalPattern(l10n.localeName);
    final target = widget.target;
    final targetLabel = target == null
        ? null
        : [
            l10n.seriesTargetReps(target.reps),
            if (target.weightKg case final weight?)
              l10n.seriesTargetLoad(numberFormat.format(weight)),
            if (target.chainWeightKg case final chains?)
              l10n.seriesTargetChainLoad(numberFormat.format(chains)),
          ].join(' · ');

    return Material(
      color: widget.isCompleted
          ? colorScheme.tertiary.withValues(alpha: 0.08)
          : colorScheme.surface,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: widget.isCompleted
                ? colorScheme.tertiary
                : colorScheme.outline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (targetLabel != null) ...[
              const SizedBox(height: AppSpacing.xSmall),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.small,
                children: [
                  Text(targetLabel, style: theme.textTheme.bodySmall),
                  if (!widget.isCompleted && !widget.isLocked)
                    TextButton(
                      onPressed: () {
                        widget.onUseTarget?.call();
                        if (target!.weightKg case final weight?) {
                          _weightController.text = _formatWeight(weight);
                        }
                        if (target.chainWeightKg case final chains?) {
                          _chainWeightController.text = _formatWeight(chains);
                        }
                        _repetitionsController.text = target.reps.toString();
                        setState(() {});
                      },
                      child: Text(l10n.seriesTargetUse),
                    ),
                ],
              ),
            ],
            if (previousReps != null) ...[
              const SizedBox(height: AppSpacing.xSmall),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.small,
                children: [
                  Text(
                    previousWeight == null
                        ? l10n.previousSetReps(previousReps)
                        : l10n.previousSetWeightAndReps(
                            NumberFormat.decimalPattern(
                              l10n.localeName,
                            ).format(previousWeight),
                            previousReps,
                          ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (widget.showChains && previousChains != null)
                    Text(
                      l10n.seriesTargetChainLoad(
                        numberFormat.format(previousChains),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  if (!widget.isCompleted && !widget.isLocked)
                    TextButton(
                      onPressed: () {
                        widget.onUsePrevious();
                        _weightController.text = previousWeight == null
                            ? ''
                            : _formatWeight(previousWeight);
                        _repetitionsController.text = previousReps.toString();
                        _chainWeightController.text = previousChains == null
                            ? ''
                            : _formatWeight(previousChains);
                        setState(() {});
                      },
                      child: Text(l10n.usePreviousSet),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _SeriesMetricField(
                    enabled: !widget.isLocked,
                    label: widget.showChains
                        ? l10n.seriesBaseWeightLabel
                        : widget.weightLabel,
                    hint: 'kg',
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: widget.onWeightChanged,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SeriesMetricField(
                    enabled: !widget.isLocked,
                    label: widget.repetitionsLabel,
                    hint: 'reps',
                    controller: _repetitionsController,
                    keyboardType: TextInputType.number,
                    onChanged: widget.onRepetitionsChanged,
                  ),
                ),
              ],
            ),
            if (widget.showChains) ...[
              const SizedBox(height: AppSpacing.small),
              _SeriesMetricField(
                enabled: !widget.isLocked,
                label: l10n.seriesChainWeightLabel,
                hint: 'kg',
                errorText: _invalidChainWeight
                    ? l10n.seriesTargetInvalidLoad
                    : null,
                controller: _chainWeightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (raw) {
                  widget.onChainWeightChanged(raw);
                  setState(() {});
                },
              ),
            ],
            const SizedBox(height: 10),
            GymCompletionToggle(
              isCompleted: widget.isCompleted,
              label: widget.completionLabel,
              completedLabel: widget.completedLabel,
              onPressed: widget.isLocked || _invalidChainWeight
                  ? null
                  : widget.onTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _SeriesMetricField extends StatelessWidget {
  const _SeriesMetricField({
    required this.enabled,
    required this.label,
    required this.hint,
    required this.controller,
    required this.keyboardType,
    required this.onChanged,
    this.errorText,
  });

  final bool enabled;
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final ValueChanged<String> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        labelText: label,
        labelStyle: Theme.of(context).textTheme.bodySmall,
        hintText: hint,
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
      ),
    );
  }
}

String _formatWeight(double value) {
  if (value == value.toInt()) {
    return value.toInt().toString();
  }
  return value.toString();
}

class _WorkoutStat extends StatelessWidget {
  const _WorkoutStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: primary,
            fontSize: 26,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
