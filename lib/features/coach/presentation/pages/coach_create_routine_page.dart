import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/routine_builder_controller.dart';
import '../../domain/routine_builder_models.dart';
import '../../../workout/application/workout_exercise_metadata_resolver.dart';
import '../../../workout/presentation/training_method_fields.dart';
import '../localization/routine_save_errors.dart';
import '../widgets/series_targets_editor.dart';
import 'routine_volume_page.dart';
import '../../../workout/presentation/pages/training_tour_page.dart';
import '../widgets/training_method_picker.dart';
import 'coach_assign_routine_page.dart';
import 'coach_exercise_library_page.dart';

class CoachCreateRoutinePage extends StatefulWidget {
  const CoachCreateRoutinePage({
    super.key,
    required this.getExercisesUseCase,
    this.selfAssignWorkout,
    this.selfUserId,
    this.isCurrentAccount,
    this.onSelfRoutineSaved,
    this.editing,
    this.manageWorkouts,
    this.routineCalculations,
    this.loadTrainingTour,
  }) : assert(
         (selfAssignWorkout == null && selfUserId == null) ||
             (selfAssignWorkout != null && selfUserId != null),
       );

  final GetExercisesUseCase getExercisesUseCase;
  final AssignWorkoutUseCase? selfAssignWorkout;
  final String? selfUserId;
  final bool Function()? isCurrentAccount;
  final Future<void> Function()? onSelfRoutineSaved;
  final Workout? editing;
  final WorkoutManagementPort? manageWorkouts;
  final RoutineCalculations? routineCalculations;
  final LoadTrainingTour? loadTrainingTour;
  static const routeName = '/coach/create-routine';

  bool get isSelfService => selfAssignWorkout != null;

  @override
  State<CoachCreateRoutinePage> createState() => _CoachCreateRoutinePageState();
}

class _CoachCreateRoutinePageState extends State<CoachCreateRoutinePage> {
  late final RoutineBuilderController _controller;
  late final TextEditingController _nameController;
  late final TextEditingController _durationController;
  bool _savingSelf = false;
  bool _showValidationErrors = false;
  DateTime? _startDate;

  @override
  void initState() {
    super.initState();
    final existing = widget.editing;
    final initial = existing == null
        ? null
        : RoutineDraft.fromWorkout(existing);
    _controller = RoutineBuilderController(initialDraft: initial);
    _nameController = TextEditingController(text: initial?.name);
    _durationController = TextEditingController(
      text: (initial?.durationWeeks ?? 8).toString(),
    );
    _startDate = existing?.startDate;
    if (initial != null) _loadExerciseNames(initial);
  }

  Future<void> _loadExerciseNames(RoutineDraft draft) async {
    final metadata =
        await WorkoutExerciseMetadataResolver(
          getExercisesUseCase: widget.getExercisesUseCase,
        ).resolve({
          for (final day in draft.days)
            for (final exercise in day.exercises) exercise.exerciseId,
        });
    if (mounted) _controller.applyExerciseNames(metadata);
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _continueToAssignment() async {
    final l10n = AppLocalizations.of(context);
    final draft = _controller.draft;
    if (!_showValidationErrors) setState(() => _showValidationErrors = true);
    if (draft.name.trim().isEmpty) {
      _message(l10n.createRoutineNameRequired);
      return;
    }
    if (!draft.hasValidDuration) {
      _message(
        l10n.createRoutineDurationRange(
          RoutineDraft.minimumDurationWeeks,
          RoutineDraft.maximumDurationWeeks,
        ),
      );
      return;
    }
    final incomplete = draft.daysWithoutExercises;
    if (incomplete.isNotEmpty) {
      _controller.selectDay(draft.days.indexOf(incomplete.first));
      _message(
        l10n.createRoutineIncompleteDays(
          incomplete.map((day) => _dayLabel(day.day)).join(', '),
        ),
      );
      return;
    }
    for (final (dayIndex, day) in draft.days.indexed) {
      final dayLabel = _dayLabel(day.day);
      if (day.exercises.length > WorkoutDayPlan.maximumExercises) {
        _controller.selectDay(dayIndex);
        _message(
          l10n.createRoutineTooManyExercises(
            dayLabel,
            WorkoutDayPlan.maximumExercises,
          ),
        );
        return;
      }
      for (final exercise in day.exercises) {
        for (final (label, value, limit) in [
          (l10n.setsLabel, exercise.sets, RoutineExerciseDraft.maximumSets),
          (l10n.repsLabel, exercise.reps, RoutineExerciseDraft.maximumReps),
          (
            '${l10n.restLabel} (s)',
            exercise.restSeconds,
            RoutineExerciseDraft.maximumRestSeconds,
          ),
        ]) {
          if (RoutineExerciseDraft.isValidCount(value, limit)) continue;
          _controller.selectDay(dayIndex);
          _message(
            l10n.createRoutineExerciseValueRange(
              dayLabel,
              exercise.name,
              label,
              limit,
            ),
          );
          return;
        }
      }
    }
    if (widget.editing != null) {
      await _saveChanges(draft);
      return;
    }
    if (widget.isSelfService) {
      await _saveForCurrentUser(draft);
      return;
    }
    final currentArgs = ModalRoute.of(context)?.settings.arguments;
    final preselected = currentArgs is AssignRoutineArgs
        ? currentArgs.preselectedClients
        : const <AssignableClient>[];
    Navigator.of(context).pushNamed(
      CoachAssignRoutinePage.routeName,
      arguments: AssignRoutineArgs(
        routine: draft,
        preselectedClients: preselected,
      ),
    );
  }

  Future<void> _chooseStartDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = _startDate ?? today;
    final last = today.add(const Duration(days: 365));
    final selected = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: current.isBefore(today) ? current : today,
      lastDate: current.isAfter(last) ? current : last,
      selectableDayPredicate: (date) =>
          !date.isBefore(today) ||
          DateUtils.isSameDay(date, widget.editing?.startDate),
    );
    if (mounted && selected != null) setState(() => _startDate = selected);
  }

  Future<void> _saveChanges(RoutineDraft draft) async {
    if (_savingSelf || widget.isCurrentAccount?.call() == false) return;
    final existing = widget.editing!;
    final start = _startDate;
    if (start == null) {
      await _chooseStartDate();
      if (!mounted || _startDate == null) return;
    }
    setState(() => _savingSelf = true);
    try {
      await widget.manageWorkouts!.updateWorkout(
        existing.routineId,
        existing.version,
        draft.toCommand(
          userId: existing.userId,
          startDate: _startDate!,
          notes: existing.notes,
        ),
      );
      if (!mounted || widget.isCurrentAccount?.call() == false) return;
      _message(AppLocalizations.of(context).routineChangesSaved);
      Navigator.of(context).pop(true);
    } on WorkoutException catch (error) {
      if (mounted) {
        _message(routineSaveErrorMessage(AppLocalizations.of(context), error));
      }
    } on Object {
      if (mounted) {
        _message(AppLocalizations.of(context).routineManagementError);
      }
    } finally {
      if (mounted) setState(() => _savingSelf = false);
    }
  }

  Future<void> _saveForCurrentUser(RoutineDraft draft) async {
    if (_savingSelf || widget.isCurrentAccount?.call() == false) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startDate = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (startDate == null || !mounted) return;

    setState(() => _savingSelf = true);
    try {
      final saved = await widget.selfAssignWorkout!(
        draft.toCommand(userId: widget.selfUserId!, startDate: startDate),
      );
      if (saved.userId != widget.selfUserId || saved.routineId.isEmpty) {
        throw const WorkoutException(WorkoutErrorCode.invalidResponse);
      }
      await widget.onSelfRoutineSaved?.call();
      if (!mounted || widget.isCurrentAccount?.call() == false) return;
      _message(AppLocalizations.of(context).selfRoutineSaved);
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on WorkoutException catch (error) {
      if (mounted) {
        _message(routineSaveErrorMessage(AppLocalizations.of(context), error));
      }
    } on Object {
      if (mounted) {
        _message(AppLocalizations.of(context).routineAssignmentError);
      }
    } finally {
      if (mounted && widget.isCurrentAccount?.call() != false) {
        setState(() => _savingSelf = false);
      }
    }
  }

  Future<void> _selectExercises() async {
    final selected = await Navigator.of(
      context,
    ).pushNamed(CoachExerciseLibraryPage.routeName, arguments: true);
    if (!mounted || selected is! List<ExerciseCatalogItem>) return;
    final added = _controller.addExercisesFromCatalog(
      selected,
      Localizations.localeOf(context).languageCode,
    );
    final l10n = AppLocalizations.of(context);
    if (added == 0) {
      _message(l10n.selectedExercisesAlreadyAdded);
      return;
    }
    _message(l10n.exercisesAddedToDay(added));
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _dayLabel(WorkoutDay day) {
    final spanish = Localizations.localeOf(context).languageCode == 'es';
    return switch (day) {
      WorkoutDay.monday => spanish ? 'Lunes' : 'Monday',
      WorkoutDay.tuesday => spanish ? 'Martes' : 'Tuesday',
      WorkoutDay.wednesday => spanish ? 'Miércoles' : 'Wednesday',
      WorkoutDay.thursday => spanish ? 'Jueves' : 'Thursday',
      WorkoutDay.friday => spanish ? 'Viernes' : 'Friday',
      WorkoutDay.saturday => spanish ? 'Sábado' : 'Saturday',
      WorkoutDay.sunday => spanish ? 'Domingo' : 'Sunday',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editing != null
              ? l10n.editRoutineAction
              : widget.isSelfService
              ? l10n.selfCreateRoutineAction
              : l10n.trainerCreateWorkoutAction,
        ),
        actions: [
          TextButton.icon(
            onPressed: _savingSelf ? null : _continueToAssignment,
            icon: _savingSelf
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    widget.isSelfService || widget.editing != null
                        ? Icons.save_rounded
                        : Icons.arrow_forward_rounded,
                  ),
            label: Text(l10n.saveRoutineAction),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final day = _controller.selectedDay;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.medium),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (widget.editing != null)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(l10n.routineStartDateLabel),
                                subtitle: Text(
                                  _startDate == null
                                      ? l10n.valueNotAvailable
                                      : MaterialLocalizations.of(
                                          context,
                                        ).formatCompactDate(_startDate!),
                                ),
                                trailing: const Icon(
                                  Icons.edit_calendar_outlined,
                                ),
                                onTap: _savingSelf ? null : _chooseStartDate,
                              ),
                            if (widget.routineCalculations case final catalog?
                                when _controller.draft.totalExercises > 0)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.bar_chart_rounded),
                                title: Text(l10n.routineCalcVolume),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => RoutineVolumePage(
                                      load: () => catalog.weeklyVolume([
                                        for (final day
                                            in _controller.draft.days)
                                          for (final e in day.exercises)
                                            (
                                              exerciseId: e.exerciseId,
                                              sets: e.sets,
                                            ),
                                      ]),
                                    ),
                                  ),
                                ),
                              ),
                            if (widget.loadTrainingTour case final load?)
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton.icon(
                                  icon: const Icon(Icons.tour_outlined),
                                  label: Text(l10n.trainingTourTitle),
                                  onPressed: () {
                                    final exercise = day.exercises.firstOrNull;
                                    final facts = trainingTourFacts(
                                      l10n,
                                      name: _controller.draft.name,
                                      weeks: _controller.draft.durationWeeks,
                                      day: _dayLabel(day.day),
                                      exercise: exercise?.name,
                                      sets: exercise?.sets,
                                      reps: exercise == null
                                          ? null
                                          : WorkoutSetTarget.repetitionRange(
                                              exercise.seriesTargets,
                                              exercise.reps,
                                            ),
                                      rest: exercise?.restSeconds,
                                      notes: exercise?.notes,
                                    );
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => TrainingTourPage(
                                          load: load,
                                          screen: TrainingTourScreen.editor,
                                          facts: facts,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            _buildRoutineFields(l10n),
                            const SizedBox(height: AppSpacing.medium),
                            _buildDaySelector(context),
                            const SizedBox(height: AppSpacing.medium),
                          ],
                        ),
                      ),
                      GymSurface.sliver(
                        child: SliverMainAxisGroup(
                          key: ValueKey(day.day),
                          slivers: [
                            SliverToBoxAdapter(
                              child: _buildDayHeader(context, day),
                            ),
                            if (day.exercises.isNotEmpty)
                              _buildExerciseList(day),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRoutineFields(AppLocalizations l10n) => GymSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GymLabeledField(
          label: l10n.routineNameLabel,
          child: TextField(
            controller: _nameController,
            maxLength: 120,
            onChanged: _controller.updateRoutineName,
            decoration: InputDecoration(
              hintText: l10n.newRoutineHint,
              errorText:
                  _showValidationErrors && _controller.draft.name.trim().isEmpty
                  ? l10n.createRoutineNameRequired
                  : null,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        GymLabeledField(
          label: l10n.durationWeeksLabel,
          child: TextField(
            controller: _durationController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: _controller.updateDurationWeeks,
            decoration: InputDecoration(
              helperText:
                  '${RoutineDraft.minimumDurationWeeks}–${RoutineDraft.maximumDurationWeeks}',
              errorText:
                  _showValidationErrors && !_controller.draft.hasValidDuration
                  ? l10n.createRoutineDurationRange(
                      RoutineDraft.minimumDurationWeeks,
                      RoutineDraft.maximumDurationWeeks,
                    )
                  : null,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildDaySelector(BuildContext context) {
    final theme = Theme.of(context);
    final availableDays = _controller.availableDays;
    return GymSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Días de entrenamiento',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              PopupMenuButton<WorkoutDay>(
                enabled: availableDays.isNotEmpty,
                tooltip: 'Agregar día',
                onSelected: _controller.addDay,
                itemBuilder: (_) => [
                  for (final day in availableDays)
                    PopupMenuItem(value: day, child: Text(_dayLabel(day))),
                ],
                child: const Chip(
                  avatar: Icon(Icons.add_rounded, size: 18),
                  label: Text('Agregar día'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in _controller.draft.days.asMap().entries)
                ChoiceChip(
                  label: Text(_dayLabel(entry.value.day)),
                  selected: entry.key == _controller.selectedDayIndex,
                  onSelected: (_) => _controller.selectDay(entry.key),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayHeader(BuildContext context, RoutineDayDraft day) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _dayLabel(day.day),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (_controller.draft.days.length > 1)
              IconButton(
                tooltip: 'Quitar día',
                onPressed: _controller.removeSelectedDay,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.medium),
        ElevatedButton.icon(
          onPressed: _selectExercises,
          icon: const Icon(Icons.search_rounded),
          label: Text(l10n.selectExercisesAction),
        ),
        const SizedBox(height: AppSpacing.medium),
        if (day.exercises.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Text(
              l10n.emptyRoutineDay,
              textAlign: TextAlign.center,
              style: _showValidationErrors
                  ? TextStyle(color: theme.colorScheme.error)
                  : null,
            ),
          ),
      ],
    );
  }

  Widget _buildExerciseList(RoutineDayDraft day) {
    final exercises = day.exercises;
    final exerciseIndices = {
      for (final entry in exercises.asMap().entries)
        entry.value.exerciseId: entry.key,
    };
    return SliverList.builder(
      itemCount: exercises.length,
      findChildIndexCallback: (key) =>
          key is ValueKey<String> ? exerciseIndices[key.value] : null,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return Padding(
          key: ValueKey(exercise.exerciseId),
          padding: const EdgeInsets.only(bottom: AppSpacing.medium),
          child: _ExercisePrescriptionCard(
            calculations: widget.routineCalculations,
            exercise: exercise,
            showValidationErrors: _showValidationErrors,
            exercisesInDay: exercises,
            index: index,
            total: exercises.length,
            onMoveUp: () => _controller.moveExercise(index, index - 1),
            onMoveDown: () => _controller.moveExercise(index, index + 1),
            onDelete: () => _controller.deleteExercise(exercise.exerciseId),
            onMethodChanged: (id) =>
                _controller.setTrainingMethod(exercise.exerciseId, id),
            onPrescriptionChanged: (prescription) => _controller.updateExercise(
              exercise.exerciseId,
              reps: prescription.targets.firstOrNull?.reps,
              seriesTargets: prescription.targets,
              methodSettings: prescription.settings,
            ),
            onChanged: ({sets, reps, restSeconds, notes}) {
              _controller.updateExercise(
                exercise.exerciseId,
                sets: sets,
                reps: reps,
                restSeconds: restSeconds,
                notes: notes,
              );
            },
          ),
        );
      },
    );
  }
}

class _ExercisePrescriptionCard extends StatefulWidget {
  const _ExercisePrescriptionCard({
    this.calculations,
    required this.exercise,
    required this.showValidationErrors,
    required this.index,
    required this.total,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
    required this.onMethodChanged,
    required this.onPrescriptionChanged,
    required this.exercisesInDay,
    required this.onChanged,
  });

  final RoutineCalculations? calculations;
  final RoutineExerciseDraft exercise;
  final bool showValidationErrors;
  final int index;
  final int total;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onDelete;
  final ValueChanged<String?> onMethodChanged;
  final ValueChanged<ExercisePrescription> onPrescriptionChanged;
  final List<RoutineExerciseDraft> exercisesInDay;
  final void Function({int? sets, int? reps, int? restSeconds, String? notes})
  onChanged;

  @override
  State<_ExercisePrescriptionCard> createState() =>
      _ExercisePrescriptionCardState();
}

class _ExercisePrescriptionCardState extends State<_ExercisePrescriptionCard> {
  late final TextEditingController _sets;
  late final TextEditingController _reps;
  late final TextEditingController _rest;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    _sets = TextEditingController(text: _numberText(widget.exercise.sets));
    _reps = TextEditingController(text: _numberText(widget.exercise.reps));
    _rest = TextEditingController(
      text: _numberText(widget.exercise.restSeconds),
    );
    _notes = TextEditingController(text: widget.exercise.notes ?? '');
  }

  String _numberText(int value) => value == 0 ? '' : '$value';

  @override
  void didUpdateWidget(covariant _ExercisePrescriptionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.seriesTargets != widget.exercise.seriesTargets) {
      _sets.text = '${widget.exercise.sets}';
      _reps.text = '${widget.exercise.reps}';
    }
  }

  Future<void> _editSeriesTargets(
    SeriesTargetMode mode,
    List<WorkoutMethodField> fields,
    String? methodName,
    TrainingLoadFormula? loadFormula,
  ) async {
    final result = await showModalBottomSheet<ExercisePrescription>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => SeriesTargetsEditor(
        calculations: widget.calculations,
        exercise: widget.exercise,
        mode: mode,
        fields: fields,
        methodName: methodName,
        loadFormula: loadFormula,
        exerciseOptions: {
          for (final exercise in widget.exercisesInDay)
            if (exercise.exerciseId != widget.exercise.exerciseId)
              exercise.exerciseId: exercise.name,
        },
      ),
    );
    if (mounted && result != null) widget.onPrescriptionChanged(result);
  }

  @override
  void dispose() {
    _sets.dispose();
    _reps.dispose();
    _rest.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GymSurface(
      padding: const EdgeInsets.all(AppSpacing.medium),
      borderRadius: 14,
      elevation: GymSurfaceElevation.none,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.exercise.name,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (widget.exercise.focus.isNotEmpty)
                      Text(widget.exercise.focus),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.index == 0 ? null : widget.onMoveUp,
                icon: const Icon(Icons.keyboard_arrow_up_rounded),
              ),
              IconButton(
                onPressed: widget.index == widget.total - 1
                    ? null
                    : widget.onMoveDown,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
              IconButton(
                onPressed: widget.onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.exercise.seriesTargets.isEmpty) ...[
                Expanded(
                  child: _numberField(
                    _sets,
                    l10n.setsLabel,
                    RoutineExerciseDraft.maximumSets,
                    (value) => widget.onChanged(sets: value),
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: _numberField(
                    _reps,
                    l10n.repsLabel,
                    RoutineExerciseDraft.maximumReps,
                    (value) => widget.onChanged(reps: value),
                  ),
                ),
                const SizedBox(width: AppSpacing.small),
              ],
              Expanded(
                child: _numberField(
                  _rest,
                  '${l10n.restLabel} (s)',
                  RoutineExerciseDraft.maximumRestSeconds,
                  (value) => widget.onChanged(restSeconds: value),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.small),
          TrainingMethodPicker(
            methodId: widget.exercise.trainingMethodId,
            onChanged: widget.onMethodChanged,
            seriesConfiguration: _buildSeriesConfiguration,
          ),
          const SizedBox(height: AppSpacing.small),
          TextField(
            controller: _notes,
            maxLength: 500,
            onChanged: (value) =>
                widget.onChanged(notes: value.trim().isEmpty ? '' : value),
            decoration: const InputDecoration(labelText: 'Notas (opcional)'),
          ),
        ],
      ),
    );
  }

  Widget _buildSeriesConfiguration(TrainingMethod? method) {
    final mode = SeriesTargetMode.forMethod(method);
    final fields = method?.origin == TrainingMethodOrigin.base
        ? globalMethodFields[method!.id] ?? const <WorkoutMethodField>[]
        : const <WorkoutMethodField>[];
    final targets = widget.exercise.seriesTargets;
    final formula = method?.origin == TrainingMethodOrigin.base
        ? method?.loadFormula
        : null;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pumpGoal = mode == SeriesTargetMode.pump
        ? widget.exercise.methodSettings
              .where(
                (setting) => setting.key == WorkoutMethodField.pumpTarget.name,
              )
              .firstOrNull
              ?.values
              .firstOrNull
        : null;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.small),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mode == SeriesTargetMode.ascending && targets.isEmpty)
              Text(
                method?.loadFormula == null
                    ? l10n.seriesAscendingManualHint
                    : l10n.seriesAscendingHint,
                style: theme.textTheme.bodySmall,
              ),
            if (mode == SeriesTargetMode.pump)
              Text(
                pumpGoal == null
                    ? l10n.seriesPumpHint
                    : l10n.seriesPumpGoalValue(pumpGoal),
                style: theme.textTheme.bodySmall,
              ),
            if (targets.isNotEmpty)
              Text(
                l10n.seriesTargetCount(targets.length),
                style: theme.textTheme.bodySmall,
              ),
            FilledButton.tonalIcon(
              onPressed:
                  !RoutineExerciseDraft.isValidCount(
                    widget.exercise.sets,
                    RoutineExerciseDraft.maximumSets,
                  )
                  ? null
                  : () => _editSeriesTargets(
                      mode,
                      fields,
                      fields.isEmpty
                          ? null
                          : method?.name(
                              Localizations.localeOf(context).languageCode,
                            ),
                      formula,
                    ),
              icon: const Icon(Icons.tune),
              label: Text(
                mode == SeriesTargetMode.standard
                    ? fields.isEmpty && formula == null
                          ? targets.isEmpty
                                ? l10n.seriesTargetsTitle
                                : l10n.seriesTargetsConfigured(targets.length)
                          : l10n.methodSettingsConfigure
                    : mode.title(l10n),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField(
    TextEditingController controller,
    String label,
    int max,
    ValueChanged<int> onChanged,
  ) {
    final l10n = AppLocalizations.of(context);
    final text = controller.text;
    final value = int.tryParse(text) ?? 0;
    final error = switch (text) {
      '' => l10n.createRoutineFieldRequired,
      _ when !RoutineExerciseDraft.isValidCount(value, max) =>
        l10n.createRoutineNumberRange(max),
      _ => null,
    };
    return TextField(
      controller: controller,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) => onChanged(int.tryParse(value) ?? 0),
      decoration: InputDecoration(
        labelText: label,
        errorText: widget.showValidationErrors ? error : null,
        errorMaxLines: 2,
      ),
    );
  }
}
