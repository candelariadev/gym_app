import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../workout/presentation/widgets/training_method_caption.dart';
import '../../../workout/presentation/widgets/training_method_scope.dart';
import 'training_method_editor.dart';

class TrainingMethodPicker extends StatefulWidget {
  const TrainingMethodPicker({
    super.key,
    required this.methodId,
    required this.onChanged,
    this.seriesConfiguration,
  });

  final String? methodId;
  final ValueChanged<String?> onChanged;
  final Widget Function(TrainingMethod?)? seriesConfiguration;

  @override
  State<TrainingMethodPicker> createState() => _TrainingMethodPickerState();
}

class _TrainingMethodPickerState extends State<TrainingMethodPicker> {
  int _captionVersion = 0;

  @override
  Widget build(BuildContext context) {
    final scope = TrainingMethodScope.maybeOf(context);
    if (scope == null) {
      return widget.seriesConfiguration?.call(null) ?? const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.methodId case final selected?)
          TrainingMethodCaption(
            key: ValueKey((selected, _captionVersion)),
            methodId: selected,
            afterDetails: widget.seriesConfiguration,
          )
        else if (widget.seriesConfiguration case final build?)
          build(null),
        OutlinedButton.icon(
          onPressed: () async {
            final value = await showModalBottomSheet<String>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (context) => Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: FractionallySizedBox(
                  heightFactor: 0.84,
                  child: _TrainingMethodSheet(
                    load: scope.load,
                    save: scope.saveForCurrentTrainer?.call(),
                    currentId: widget.methodId,
                  ),
                ),
              ),
            );
            if (!mounted || value == null) return;
            setState(() => _captionVersion++);
            widget.onChanged(value.isEmpty ? null : value);
          },
          icon: const Icon(Icons.tune_rounded),
          label: Text(
            widget.methodId == null
                ? l10n.trainingOptionalMethod
                : l10n.trainingChangeMethod,
          ),
        ),
      ],
    );
  }
}

class _TrainingMethodSheet extends StatefulWidget {
  const _TrainingMethodSheet({required this.load, this.save, this.currentId});

  final LoadTrainingMethods load;
  final SaveTrainingMethod? save;
  final String? currentId;

  @override
  State<_TrainingMethodSheet> createState() => _TrainingMethodSheetState();
}

class _TrainingMethodSheetState extends State<_TrainingMethodSheet> {
  late Future<List<TrainingMethod>> _methods;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _methods = widget.load();
  }

  Future<void> _edit([TrainingMethod? method]) async {
    final save = widget.save;
    if (save == null) return;
    final result = await Navigator.of(context).push<TrainingMethod>(
      MaterialPageRoute(
        builder: (context) =>
            TrainingMethodEditor(save: save, original: method),
      ),
    );
    if (!mounted) return;
    if (result != null) {
      Navigator.of(context).pop(result.id);
    } else {
      setState(() => _methods = widget.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.trainingChooseMethod,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.small),
            TextField(
              decoration: InputDecoration(
                labelText: l10n.trainingSearchMethods,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) =>
                  setState(() => _search = value.trim().toLowerCase()),
            ),
            Wrap(
              children: [
                if (widget.save != null)
                  TextButton.icon(
                    onPressed: _edit,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.trainingAddMethod),
                  ),
                if (widget.currentId != null)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(''),
                    child: Text(l10n.trainingRemoveMethod),
                  ),
              ],
            ),
            Expanded(
              child: FutureBuilder(
                future: _methods,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final catalog = snapshot.data;
                  if (catalog == null || catalog.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.trainingMethodUnavailable,
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _methods = widget.load()),
                            child: Text(l10n.trainingRetryMethods),
                          ),
                        ],
                      ),
                    );
                  }
                  final matches =
                      catalog
                          .where(
                            (method) =>
                                method
                                    .name(language)
                                    .toLowerCase()
                                    .contains(_search) ||
                                method.nameEn.toLowerCase().contains(_search),
                          )
                          .toList()
                        ..sort(
                          (a, b) => a
                              .name(language)
                              .toLowerCase()
                              .compareTo(b.name(language).toLowerCase()),
                        );
                  if (matches.isEmpty) {
                    return Center(child: Text(l10n.trainingMethodsNoResults));
                  }
                  return ListView.builder(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: matches.length,
                    itemBuilder: (context, index) {
                      final method = matches[index];
                      final selected = widget.currentId == method.id;
                      return ListTile(
                        title: Text(method.name(language)),
                        subtitle: TrainingMethodDetails(method: method),
                        selected: selected,
                        trailing: widget.save != null
                            ? IconButton(
                                tooltip: method.version == null
                                    ? l10n.trainingCustomizeMethod
                                    : l10n.trainingEditMethod,
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _edit(method),
                              )
                            : selected
                            ? const Icon(Icons.check)
                            : null,
                        onTap: () => Navigator.of(context).pop(method.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
