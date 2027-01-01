import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../core/connectivity/internet_availability_controller.dart';
import '../../../../shared/presentation/widgets/exercise_image_carousel.dart';
import '../../../../shared/presentation/widgets/exercise_youtube_player.dart';
import '../controllers/exercise_catalog_controller.dart';
import '../localization/exercise_catalog_localizations.dart';

class CoachExerciseLibraryPage extends StatefulWidget {
  const CoachExerciseLibraryPage({
    super.key,
    required this.getExercisesUseCase,
    this.updateExerciseVideoUseCase,
    this.selectionMode = false,
  });

  static const routeName = '/coach/exercise-library';

  final GetExercisesUseCase getExercisesUseCase;
  final UpdateExerciseVideoUseCase? updateExerciseVideoUseCase;
  final bool selectionMode;

  @override
  State<CoachExerciseLibraryPage> createState() =>
      _CoachExerciseLibraryPageState();
}

class _CoachExerciseLibraryPageState extends State<CoachExerciseLibraryPage> {
  late final ExerciseCatalogController _controller;
  final TextEditingController _searchController = TextEditingController();
  final Map<String, ExerciseCatalogItem> _selectedExercises = {};
  bool? _online;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final online = InternetAvailabilityScope.statusOf(context);
    final reconnected = _online == false && online == true;
    _online = online;
    if (reconnected &&
        (_controller.isLoading ||
         _controller.errorCode == ExerciseCatalogErrorCode.network ||
         _controller.errorCode == ExerciseCatalogErrorCode.timeout)) {
      _controller.retry();
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = ExerciseCatalogController(
      getExercises: widget.getExercisesUseCase,
    )..loadInitial();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exerciseCatalogTitle)),
      bottomNavigationBar: widget.selectionMode
          ? SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.medium),
              child: FilledButton.icon(
                key: const Key('confirm-exercise-selection'),
                onPressed: _selectedExercises.isEmpty
                    ? null
                    : () => Navigator.of(
                        context,
                      ).pop(_selectedExercises.values.toList(growable: false)),
                icon: const Icon(Icons.playlist_add_check_rounded),
                label: Text(
                  l10n.addSelectedExercises(_selectedExercises.length),
                ),
              ),
            )
          : null,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        _controller.updateSearch(value);
                        setState(() {});
                      },
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.exerciseSearchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  _controller.updateSearch('');
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear_rounded),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  IconButton.filledTonal(
                    tooltip: l10n.exerciseFiltersAction,
                    onPressed: () => _showFilters(context),
                    icon: Badge(
                      isLabelVisible: _controller.hasActiveFilters,
                      child: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    l10n.exerciseResultsCount(_controller.total),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (widget.selectionMode) ...[
                    const SizedBox(width: AppSpacing.small),
                    Text(
                      l10n.selectedExercisesCount(_selectedExercises.length),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (_controller.hasActiveFilters)
                    TextButton(
                      onPressed: _controller.clearFilters,
                      child: Text(l10n.exerciseClearFilters),
                    ),
                ],
              ),
            ),
            if (_online == false)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.medium,
                  vertical: 4,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.noInternetLabel,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),
              ),
            Expanded(child: _buildContent(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = _controller.items;
    if (_controller.isLoading && items.isEmpty) {
      return Center(child: GymLoadingStatus(label: l10n.loadingData));
    }
    if (_controller.errorCode != null && items.isEmpty) {
      return _CatalogMessage(
        icon: Icons.cloud_off_rounded,
        title: l10n.exerciseCatalogError(_controller.errorCode!),
        actionLabel: l10n.exerciseRetry,
        onAction: _controller.retry,
      );
    }
    if (items.isEmpty) {
      return _CatalogMessage(
        icon: Icons.search_off_rounded,
        title: l10n.exerciseEmptyTitle,
        description: l10n.exerciseEmptyDescription,
      );
    }

    return RefreshIndicator(
      onRefresh: _controller.loadInitial,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 300) {
            _controller.loadMore();
          }
          return false;
        },
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: items.length + 1,
          itemBuilder: (context, index) {
            if (index == items.length) {
              return _PaginationFooter(controller: _controller);
            }
            final exercise = items[index];
            final selected = _selectedExercises.containsKey(
              exercise.exerciseId,
            );
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.small),
              child: _ExerciseCatalogCard(
                exercise: exercise,
                selected: selected,
                onDetails: () => _showDetails(context, exercise),
                onToggle: widget.selectionMode
                    ? () => _toggleSelection(exercise)
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }

  void _toggleSelection(ExerciseCatalogItem exercise) {
    setState(() {
      if (_selectedExercises.containsKey(exercise.exerciseId)) {
        _selectedExercises.remove(exercise.exerciseId);
      } else {
        _selectedExercises[exercise.exerciseId] = exercise;
      }
    });
  }

  Future<void> _showFilters(BuildContext context) async {
    var level = _controller.filters.level;
    var category = _controller.filters.category;
    var equipment = _controller.filters.equipment;
    var muscle = _controller.filters.muscle;
    final result = await showModalBottomSheet<_FilterSelection>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final l10n = AppLocalizations.of(context);
          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                20 + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.exerciseFiltersAction,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.large),
                  GymDropdownField<String>(
                    label: l10n.exerciseLevelLabel,
                    value: level ?? '',
                    options: _options(l10n, _levels),
                    onChanged: (value) => setModalState(
                      () =>
                          level = value == null || value.isEmpty ? null : value,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  GymDropdownField<String>(
                    label: l10n.exerciseCategoryLabel,
                    value: category ?? '',
                    options: _options(l10n, _categories),
                    onChanged: (value) => setModalState(
                      () => category = value == null || value.isEmpty
                          ? null
                          : value,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  GymDropdownField<String>(
                    label: l10n.equipmentLabel,
                    value: equipment ?? '',
                    options: _options(l10n, _equipment),
                    onChanged: (value) => setModalState(
                      () => equipment = value == null || value.isEmpty
                          ? null
                          : value,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  GymDropdownField<String>(
                    label: l10n.exerciseMuscleLabel,
                    value: muscle ?? '',
                    options: _options(l10n, _muscles),
                    onChanged: (value) => setModalState(
                      () => muscle = value == null || value.isEmpty
                          ? null
                          : value,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(
                      _FilterSelection(
                        level: level,
                        category: category,
                        equipment: equipment,
                        muscle: muscle,
                      ),
                    ),
                    child: Text(l10n.exerciseApplyFilters),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pop(const _FilterSelection()),
                    child: Text(l10n.exerciseClearFilters),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (result == null || !mounted) return;
    await _controller.applyFilters(
      level: result.level,
      category: result.category,
      equipment: result.equipment,
      muscle: result.muscle,
    );
  }

  List<GymSelectOption<String>> _options(
    AppLocalizations l10n,
    List<String> values,
  ) => [
    GymSelectOption(value: '', label: l10n.exerciseAllFilter),
    ...values.map(
      (value) =>
          GymSelectOption(value: value, label: l10n.exerciseTaxonomy(value)),
    ),
  ];

  Future<void> _showDetails(
    BuildContext context,
    ExerciseCatalogItem exercise,
  ) async {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final instructions = exercise.instructions.resolve(language);
    final imageUrls = const ExerciseImageUrlResolver().resolveAll(
      exercise.images,
    );
    final hasVideo = youtubeVideoId(exercise.youtubeUrl ?? '') != null;
    final metadata = _buildExerciseMetadata(
      l10n: l10n,
      language: language,
      exercise: exercise,
    );
    final action = await showModalBottomSheet<_ExerciseDetailAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.large,
                AppSpacing.small,
                AppSpacing.small,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      exercise.name.resolve(language),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const CloseButton(),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.large,
                  AppSpacing.small,
                  AppSpacing.large,
                  AppSpacing.large,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (imageUrls.isNotEmpty &&
                        (!hasVideo ||
                            !InternetAvailabilityScope.isOnline(context))) ...[
                      ExerciseImageCarousel(imageUrls: imageUrls),
                      const SizedBox(height: AppSpacing.medium),
                    ],
                    if (metadata.isNotEmpty) ...[
                      Text(
                        l10n.exerciseDetailsTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.small),
                      _AttributeChips(items: metadata),
                      const SizedBox(height: AppSpacing.medium),
                    ],
                    Text(
                      l10n.exerciseInstructionsTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.small),
                    if (instructions.isEmpty)
                      Text(l10n.exerciseNoInstructions)
                    else
                      ...instructions.indexed.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.small,
                          ),
                          child: Text('${entry.$1 + 1}. ${entry.$2}'),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.large),
                    if (widget.selectionMode)
                      FilledButton.icon(
                        onPressed: () => Navigator.of(
                          context,
                        ).pop(_ExerciseDetailAction.toggleSelection),
                        icon: Icon(
                          _selectedExercises.containsKey(exercise.exerciseId)
                              ? Icons.remove_circle_outline_rounded
                              : Icons.add_rounded,
                        ),
                        label: Text(
                          _selectedExercises.containsKey(exercise.exerciseId)
                              ? l10n.removeSelectionAction
                              : l10n.commonAdd,
                        ),
                      ),
                    if (hasVideo &&
                        InternetAvailabilityScope.isOnline(context)) ...[
                      const SizedBox(height: AppSpacing.small),
                      OutlinedButton.icon(
                        onPressed: () => showExerciseYoutubePlayer(
                          context,
                          youtubeUrl: exercise.youtubeUrl!,
                        ),
                        icon: const Icon(Icons.play_circle_outline_rounded),
                        label: Text(l10n.exerciseVideoPlay),
                      ),
                    ],
                    if (widget.updateExerciseVideoUseCase != null) ...[
                      const SizedBox(height: AppSpacing.small),
                      TextButton.icon(
                        onPressed: () => Navigator.of(
                          context,
                        ).pop(_ExerciseDetailAction.editVideo),
                        icon: const Icon(Icons.video_settings_outlined),
                        label: Text(
                          exercise.youtubeUrl?.isNotEmpty == true
                              ? l10n.exerciseVideoEdit
                              : l10n.exerciseVideoAssign,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;

    switch (action) {
      case _ExerciseDetailAction.toggleSelection:
        _toggleSelection(exercise);
      case _ExerciseDetailAction.editVideo:
        // Let the modal route finish detaching its inherited dependencies
        // before mounting a dialog on the page Navigator.
        await WidgetsBinding.instance.endOfFrame;
        if (mounted) await _editExerciseVideo(exercise);
    }
  }

  Future<void> _editExerciseVideo(ExerciseCatalogItem exercise) async {
    final updater = widget.updateExerciseVideoUseCase;
    if (updater == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final value = await showDialog<String>(
      context: context,
      builder: (_) =>
          _ExerciseVideoEditorDialog(initialUrl: exercise.youtubeUrl ?? ''),
    );
    if (value == null || !mounted) return;
    try {
      final updated = await updater(
        exerciseId: exercise.exerciseId,
        youtubeUrl: value,
      );
      _controller.replaceItem(updated);
      if (_selectedExercises.containsKey(updated.exerciseId)) {
        setState(() => _selectedExercises[updated.exerciseId] = updated);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value.isEmpty ? l10n.exerciseVideoRemoved : l10n.exerciseVideoSaved,
          ),
        ),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.exerciseVideoSaveError)));
    }
  }
}

enum _ExerciseDetailAction { toggleSelection, editVideo }

class _ExerciseVideoEditorDialog extends StatefulWidget {
  const _ExerciseVideoEditorDialog({required this.initialUrl});

  final String initialUrl;

  @override
  State<_ExerciseVideoEditorDialog> createState() =>
      _ExerciseVideoEditorDialogState();
}

class _ExerciseVideoEditorDialogState
    extends State<_ExerciseVideoEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.exerciseVideoTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: l10n.exerciseVideoUrlLabel,
            hintText: 'https://www.youtube.com/watch?v=...',
            helperText: l10n.exerciseVideoUrlHelp,
          ),
          validator: (raw) {
            final normalized = raw?.trim() ?? '';
            if (normalized.isEmpty) return null;
            final uri = Uri.tryParse(normalized);
            final host = uri?.host.toLowerCase();
            if (uri?.scheme != 'https' ||
                !const {
                  'youtube.com',
                  'www.youtube.com',
                  'm.youtube.com',
                  'youtu.be',
                }.contains(host)) {
              return l10n.exerciseVideoInvalid;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() != true) return;
            Navigator.of(context).pop(_controller.text.trim());
          },
          child: Text(l10n.exerciseVideoSave),
        ),
      ],
    );
  }
}

class _ExerciseCatalogCard extends StatelessWidget {
  const _ExerciseCatalogCard({
    required this.exercise,
    required this.selected,
    required this.onDetails,
    this.onToggle,
  });

  final ExerciseCatalogItem exercise;
  final bool selected;
  final VoidCallback onDetails;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final imageUrls = const ExerciseImageUrlResolver().resolveAll(
      exercise.images,
    );
    final imageUrl = imageUrls.isEmpty ? null : imageUrls.first;
    final tags = <String>[
      if (exercise.level != null) exercise.level!,
      if (exercise.equipment != null) exercise.equipment!,
      ...exercise.primaryMuscles.take(2),
    ];
    final metadata = _buildExerciseMetadata(
      l10n: l10n,
      language: language,
      exercise: exercise,
    );
    final name = exercise.name.resolve(language);
    final initial = name.isEmpty ? '?' : name.characters.first;
    return GymSurface(
      elevation: GymSurfaceElevation.none,
      borderColor: selected
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.outlineVariant,
      child: InkWell(
        onTap: onDetails,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _ExerciseImageAvatar(imageUrl: imageUrl, fallback: initial),
                const SizedBox(width: AppSpacing.small),
                Expanded(
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onToggle != null)
                  IconButton(
                    key: Key('exercise-selection-${exercise.exerciseId}'),
                    tooltip: selected
                        ? l10n.removeSelectionAction
                        : l10n.commonAdd,
                    onPressed: onToggle,
                    icon: Icon(
                      selected
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                    ),
                  ),
              ],
            ),
            if (metadata.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.small),
              _AttributeChips(items: metadata),
            ],
            if (tags.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.small),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags
                    .map((tag) => GymTag(label: l10n.exerciseTaxonomy(tag)))
                    .toList(growable: false),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExerciseImageAvatar extends StatelessWidget {
  const _ExerciseImageAvatar({this.imageUrl, required this.fallback});

  final String? imageUrl;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null) {
      return CircleAvatar(child: Text(fallback));
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: 40,
        height: 40,
        memCacheWidth: (40 * MediaQuery.devicePixelRatioOf(context)).ceil(),
        fit: BoxFit.cover,
        errorWidget: (_, _, _) => CircleAvatar(child: Text(fallback)),
        placeholder: (_, _) => CircleAvatar(child: Text(fallback)),
      ),
    );
  }
}

class _Attribute {
  const _Attribute({required this.label, required this.value});

  final String label;
  final String value;
}

class _AttributeChips extends StatelessWidget {
  const _AttributeChips({required this.items});

  final List<_Attribute> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items
          .map((item) => GymTag(label: '${item.label}: ${item.value}'))
          .toList(growable: false),
    );
  }
}

List<_Attribute> _buildExerciseMetadata({
  required AppLocalizations l10n,
  required String language,
  required ExerciseCatalogItem exercise,
}) {
  final metadata = <_Attribute>[];

  void addIfNotEmpty(String label, String? rawValue) {
    final value = rawValue?.trim();
    if (value != null && value.isNotEmpty) {
      metadata.add(_Attribute(label: label, value: value));
    }
  }

  addIfNotEmpty(l10n.exerciseLevelLabel, exercise.level);
  addIfNotEmpty(l10n.exerciseCategoryLabel, exercise.category);

  if (language == 'es') {
    addIfNotEmpty('Fuerza', exercise.force);
    addIfNotEmpty('Mecánica', exercise.mechanic);
    addIfNotEmpty('Equipo', exercise.equipment);
  } else {
    addIfNotEmpty('Force', exercise.force);
    addIfNotEmpty('Mechanic', exercise.mechanic);
    addIfNotEmpty('Equipment', exercise.equipment);
  }

  if (exercise.primaryMuscles.isNotEmpty) {
    metadata.add(
      _Attribute(
        label: l10n.exerciseMuscleLabel,
        value: exercise.primaryMuscles.join(', '),
      ),
    );
  }
  if (exercise.secondaryMuscles.isNotEmpty) {
    metadata.add(
      _Attribute(
        label: language == 'es' ? 'Músculos secundarios' : 'Secondary muscles',
        value: exercise.secondaryMuscles.join(', '),
      ),
    );
  }

  return metadata;
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({required this.controller});

  final ExerciseCatalogController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (controller.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.medium),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (controller.errorCode != null) {
      return TextButton.icon(
        onPressed: controller.loadMore,
        icon: const Icon(Icons.refresh_rounded),
        label: Text(l10n.exerciseRetry),
      );
    }
    if (!controller.hasMore) return const SizedBox.shrink();
    return TextButton(
      onPressed: controller.loadMore,
      child: Text(l10n.exerciseLoadMore),
    );
  }
}

class _CatalogMessage extends StatelessWidget {
  const _CatalogMessage({
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: AppSpacing.medium),
            Text(title, textAlign: TextAlign.center),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.small),
              Text(description!, textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.medium),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterSelection {
  const _FilterSelection({
    this.level,
    this.category,
    this.equipment,
    this.muscle,
  });

  final String? level;
  final String? category;
  final String? equipment;
  final String? muscle;
}

const _levels = ['beginner', 'intermediate', 'expert'];
const _categories = [
  'strength',
  'stretching',
  'cardio',
  'powerlifting',
  'plyometrics',
  'olympic weightlifting',
  'strongman',
];
const _equipment = [
  'bands',
  'barbell',
  'body only',
  'cable',
  'dumbbell',
  'e-z curl bar',
  'exercise ball',
  'foam roll',
  'kettlebells',
  'machine',
  'medicine ball',
  'other',
];
const _muscles = [
  'abdominals',
  'abductors',
  'adductors',
  'biceps',
  'calves',
  'chest',
  'forearms',
  'glutes',
  'hamstrings',
  'lats',
  'lower back',
  'middle back',
  'neck',
  'quadriceps',
  'shoulders',
  'traps',
  'triceps',
];
