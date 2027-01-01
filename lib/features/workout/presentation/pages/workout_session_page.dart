import 'package:flutter/material.dart';
import '../widgets/training_method_caption.dart';
import '../widgets/method_prescription_summary.dart';

import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart'
    show WorkoutWallpaperAccess;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/presentation/widgets/exercise_youtube_player.dart';
import '../../../../core/branding/tenant_branding_controller.dart';
import '../../application/rest_alert.dart';
import '../../application/workout_session_store.dart';
import '../../domain/workout_session_data.dart';
import '../../domain/workout_share_summary.dart';
import '../widgets/workout_exercise_metadata_card.dart';
import '../widgets/workout_session_header.dart';
import '../widgets/workout_set_row.dart';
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
  static const _restStep = 15;

  final _topKey = GlobalKey();
  final _invalidChains = <WorkoutSetPosition>{};
  bool _restAlertExplained = false;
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

        final exerciseIndex = store.activeExerciseIndex ?? 0;
        return PopScope(
          canPop: _allowPop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _leaveSession();
          },
          child: AbsorbPointer(
            absorbing: _isSessionActionRunning,
            child: GymScrollablePage(
              header: WorkoutSessionHeader(
                store: store,
                onBack: _leaveSession,
                onPause:
                    session.sessionId.isNotEmpty &&
                        (session.status == 'IN_PROGRESS' ||
                            session.status == 'PAUSED')
                    ? _pauseSession
                    : null,
                onFinish: session.sessionId.isNotEmpty && store.canFinish
                    ? _confirmAndFinishSession
                    : null,
              ),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              bottomNavigationBar: _dock(store, l10n),
              child: KeyedSubtree(
                key: _topKey,
                child: _exercise(store, exerciseIndex, l10n),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _exercise(
    WorkoutSessionStore store,
    int exerciseIndex,
    AppLocalizations l10n,
  ) {
    final session = store.session;
    final exercise = session.exercises[exerciseIndex];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final seriesCompleted = store.seriesFor(exerciseIndex);
    final weights = store.weightsFor(exerciseIndex);
    final chainWeights = store.chainWeightsFor(exerciseIndex);
    final repetitions = store.repetitionsFor(exerciseIndex);
    final current = seriesCompleted.indexOf(false);
    final targets = exercise.seriesTargets;
    final previous = exercise.previousSets[current + 1];
    final previousReps = previous?.reps;
    final others = [
      for (var i = 1; i < session.exercises.length; i++)
        (exerciseIndex + i) % session.exercises.length,
    ];
    bool isDone(int index) => store.seriesFor(index).every((done) => done);
    final hasVideo =
        youtubeVideoId(exercise.metadata?.youtubeUrl ?? '') != null;

    return Column(
      key: ValueKey('${session.sessionId}-$exerciseIndex'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          exercise.name,
          semanticsLabel:
              '${l10n.exercisePosition(exercise.order, session.totalExercises)}. ${exercise.name}',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (exercise.focus case final focus? when focus.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(focus, style: theme.textTheme.bodyMedium),
        ],
        if (previousReps != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.previousSetLabel(
              _load(l10n, previous!.weightKg, previousReps),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 15),
          ),
          // Sin objetivo prescrito, la fila ya propone los valores anteriores.
          if (current < targets.length)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => store.usePreviousSet(exerciseIndex, current),
                child: Text(l10n.usePreviousSet),
              ),
            ),
        ],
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
            exerciseNames: {
              for (final item in session.exercises) ?item.exerciseId: item.name,
            },
          ),
        ],
        const SizedBox(height: 14),
        for (var index = 0; index < seriesCompleted.length; index++) ...[
          if (index < targets.length)
            if (targets[index].waveNumber case final wave?
                when index == 0 || targets[index - 1].waveNumber != wave)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xSmall),
                child: Text(
                  l10n.seriesWaveLabel(wave),
                  style: theme.textTheme.titleSmall,
                ),
              ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.small),
            child: WorkoutSetRow(
              number: index + 1,
              isCompleted: seriesCompleted[index],
              isCurrent: index == current,
              weight: weights[index],
              chainWeight: chainWeights[index],
              repetitions: repetitions[index],
              suggestion: store.suggestionFor(exerciseIndex, index),
              showChains: exercise.usesChains,
              onWeightChanged: (raw) =>
                  store.setSeriesWeight(exerciseIndex, index, raw),
              onChainWeightChanged: (raw) =>
                  store.setSeriesChainWeight(exerciseIndex, index, raw),
              onRepetitionsChanged: (raw) =>
                  store.setSeriesRepetitions(exerciseIndex, index, raw),
              onChainValidityChanged: (valid) {
                final set = (exercise: exerciseIndex, series: index);
                valid ? _invalidChains.remove(set) : _invalidChains.add(set);
              },
              onToggle: () =>
                  _toggleSet((exercise: exerciseIndex, series: index)),
            ),
          ),
        ],
        if (exercise.imageUrls.isNotEmpty || hasVideo) ...[
          const SizedBox(height: AppSpacing.medium),
          ExerciseYoutubeInlinePlayerCard(
            primaryColor: colors.primary,
            fallbackImageUrls: exercise.imageUrls,
            youtubeUrl: exercise.metadata?.youtubeUrl,
            actionKey: ValueKey(
              'exercise-video-${exercise.exerciseId ?? exerciseIndex}',
            ),
          ),
        ],
        WorkoutExerciseList(
          title: l10n.upcomingExercisesLabel,
          session: session,
          indexes: others.where((index) => !isDone(index)).toList(),
          onTap: _openExercise,
        ),
        WorkoutExerciseList(
          title: l10n.finishedExercisesLabel,
          session: session,
          indexes: others.where(isDone).toList()..sort(),
          onTap: _openExercise,
        ),
        if (_hasAdditionalMetadata(exercise)) ...[
          const SizedBox(height: AppSpacing.large),
          WorkoutExerciseMetadataCard(metadata: exercise.metadata!),
        ],
      ],
    );
  }

  String _load(AppLocalizations l10n, double? weight, int reps) =>
      weight == null
      ? '$reps ${l10n.repsUnitShort}'
      : l10n.setLoadValue(formatLoad(weight, l10n.localeName), reps);

  String? _nextLoad(AppLocalizations l10n, WorkoutSetPosition next) {
    final store = widget.store;
    final suggestion = store.suggestionFor(next.exercise, next.series);
    final reps =
        store.repetitionsFor(next.exercise)[next.series] ?? suggestion.reps;
    final weight =
        store.weightsFor(next.exercise)[next.series] ?? suggestion.weightKg;
    return reps == null ? null : _load(l10n, weight, reps);
  }

  String _clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  Widget _dock(WorkoutSessionStore store, AppLocalizations l10n) {
    final next = store.nextSet;
    if (next == null) {
      return GymRestDock.working(
        caption: l10n.sessionActionsReady,
        actionLabel: l10n.finishWorkoutAction,
        onAction: store.session.sessionId.isNotEmpty && store.canFinish
            ? _confirmAndFinishSession
            : null,
      );
    }
    final number = next.series + 1;
    final load = _nextLoad(l10n, next);
    final soundLabel = store.restAlertEnabled
        ? l10n.restAlertMute
        : l10n.restAlertUnmute;
    void toggleSound() => store.setRestAlertEnabled(!store.restAlertEnabled);

    if (store.isRestActive) {
      final remaining = store.remainingRestSeconds;
      return GymRestDock.resting(
        caption: l10n.restLabel,
        time: _clock(remaining),
        progress: remaining / store.restDurationSeconds,
        nextLabel: l10n.restNextSet(number),
        load: load,
        soundEnabled: store.restAlertEnabled,
        soundLabel: soundLabel,
        onToggleSound: toggleSound,
        controls: GymRestControls(
          timeSemantics: l10n.restRemainingSemantics(_clock(remaining)),
          lessLabel: l10n.restLessLabel,
          lessSemantics: l10n.restLessSemantics,
          onLess: () => store.adjustRest(-_restStep),
          moreLabel: l10n.restMoreLabel,
          moreSemantics: l10n.restMoreSemantics,
          onMore: () => store.adjustRest(_restStep),
          skipLabel: l10n.skipRestShortLabel,
          onSkip: store.skipRest,
        ),
      );
    }
    if (store.isRestFinished) {
      final overrun = store.restOverrunSeconds;
      return GymRestDock.finished(
        caption: l10n.restEndedAgo(
          overrun < 60 ? '$overrun s' : _clock(overrun),
        ),
        headline: l10n.restGoToSet(number),
        detail: load,
        actionLabel: l10n.startSetAction(number),
        soundEnabled: store.restAlertEnabled,
        soundLabel: soundLabel,
        onToggleSound: toggleSound,
        onAction: () {
          store.skipRest();
          if (next.exercise != store.activeExerciseIndex) {
            _openExercise(next.exercise);
          }
        },
      );
    }
    final exercise = store.exerciseAt(next.exercise);
    if (next.exercise != store.activeExerciseIndex) {
      return GymRestDock.working(
        caption: exercise.name,
        actionLabel: l10n.startSetAction(number),
        onAction: () => _openExercise(next.exercise),
      );
    }
    final rest =
        exercise.plannedRestSeconds ?? WorkoutSessionStore.restSecondsTotal;
    return GymRestDock.working(
      caption: rest > 0 && store.remainingSetsCount > 1
          ? l10n.restUpcoming(_clock(rest))
          : load ?? exercise.name,
      actionLabel: l10n.finishSetAction(number),
      onAction: () => _toggleSet(next),
    );
  }

  void _toggleSet(WorkoutSetPosition set) {
    final store = widget.store;
    final l10n = AppLocalizations.of(context);
    if (store.seriesFor(set.exercise)[set.series]) {
      store.skipRest();
      store.toggleSeries(set.exercise, set.series);
      return;
    }
    final invalidChains = _invalidChains.contains(set);
    if (invalidChains || !store.completeSeries(set.exercise, set.series)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            invalidChains
                ? l10n.seriesTargetInvalidLoad
                : l10n.progressInvalidSet,
          ),
        ),
      );
      return;
    }
    final exercise = store.exerciseAt(set.exercise);
    if (store.seriesFor(set.exercise).every((done) => done)) {
      store.completeExercise(set.exercise);
      if (store.activeExerciseIndex != set.exercise) _scrollToTop();
    }
    if (store.nextSet == null) {
      store.skipRest();
      return;
    }
    store.startRestTimer(
      seconds: exercise.plannedRestSeconds,
      alert: (next) => RestAlertCopy(
        title: l10n.restAlertTitle,
        body: l10n.restAlertBody(
          next.series + 1,
          store.exerciseAt(next.exercise).name,
        ),
      ),
    );
    _explainRestAlertLimits();
  }

  /// Dice una vez por sesión si el aviso no llegará a tiempo con el teléfono
  /// bloqueado, y cómo corregirlo.
  Future<void> _explainRestAlertLimits() async {
    if (_restAlertExplained || !widget.store.restAlertEnabled) return;
    _restAlertExplained = true;
    final delivery = await widget.store.restAlertDelivery;
    if (!mounted || delivery == RestAlertDelivery.exact) return;
    final l10n = AppLocalizations.of(context);
    final blocked = delivery == RestAlertDelivery.blocked;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        persist: false,
        duration: const Duration(seconds: 8),
        content: Text(
          blocked ? l10n.restAlertBlockedMessage : l10n.restAlertDelayedMessage,
        ),
        action: SnackBarAction(
          label: blocked
              ? l10n.restAlertBlockedAction
              : l10n.restAlertDelayedAction,
          onPressed: () => widget.store.openRestAlertSettings(delivery),
        ),
      ),
    );
  }

  void _openExercise(int exerciseIndex) {
    widget.store.focusExercise(exerciseIndex);
    _scrollToTop();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final top = _topKey.currentContext;
      if (!mounted || top == null) return;
      Scrollable.ensureVisible(
        top,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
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
    if (succeeded) widget.store.skipRest();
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
