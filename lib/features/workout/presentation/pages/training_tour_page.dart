import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';

Map<String, String> trainingTourFacts(
  AppLocalizations l, {
  required String name,
  required int? weeks,
  required String? day,
  required String? exercise,
  required int? sets,
  required String? reps,
  required int? rest,
  required String? notes,
}) {
  final plan = [
    if (name.trim().isNotEmpty) name,
    if (weeks != null) l.weeksValue(weeks),
    ?day,
  ];
  return {
    if (plan.isNotEmpty) 'plan': plan.join(' · '),
    if (exercise != null && sets != null && reps != null)
      'exercise': [
        if (exercise.isNotEmpty) exercise,
        l.tourPrescription(sets, reps),
      ].join(' · '),
    if (notes != null && notes.trim().isNotEmpty)
      'notes': [
        if (exercise != null && exercise.isNotEmpty) exercise,
        notes.trim(),
      ].join(' · '),
    if (rest != null)
      'rest': [
        if (exercise != null && exercise.isNotEmpty) exercise,
        l.restSecondsValue(rest),
      ].join(' · '),
  };
}

class TrainingTourPage extends StatefulWidget {
  const TrainingTourPage({
    super.key,
    required this.load,
    required this.screen,
    required this.facts,
  });
  final LoadTrainingTour load;
  final TrainingTourScreen screen;
  final Map<String, String> facts;

  @override
  State<TrainingTourPage> createState() => _TrainingTourPageState();
}

class _TrainingTourPageState extends State<TrainingTourPage> {
  String? _language;
  late Future<List<TrainingTourStep>> _request;
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (_language != language) {
      _language = language;
      _reload();
    }
  }

  void _reload() {
    _index = 0;
    _request = widget.load(widget.screen, _language!);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.trainingTourTitle),
        leading: const CloseButton(),
      ),
      body: SafeArea(
        child: FutureBuilder<List<TrainingTourStep>>(
          future: _request,
          builder: (context, result) {
            if (result.connectionState != ConnectionState.done) {
              return Center(child: GymLoadingStatus(label: l.loadingData));
            }
            final steps = result.data ?? const <TrainingTourStep>[];
            if (result.hasError || steps.isEmpty) {
              return GymScrollablePage(
                child: Column(
                  children: [
                    Text(result.hasError ? l.tourLoadError : l.tourEmpty),
                    if (result.hasError)
                      TextButton(
                        onPressed: () => setState(_reload),
                        child: Text(l.trainingRetryMethods),
                      ),
                  ],
                ),
              );
            }
            final step = steps[_index];
            final last = _index == steps.length - 1;
            return GymScrollablePage(
              child: GymSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.tourStep(_index + 1, steps.length),
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.small),
                    LinearProgressIndicator(value: (_index + 1) / steps.length),
                    const SizedBox(height: AppSpacing.large),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        step.title,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    Text(step.body, style: theme.textTheme.bodyLarge),
                    if (widget.facts[step.anchor] case final fact?) ...[
                      const Divider(height: AppSpacing.large),
                      Text(
                        l.tourYourRoutine,
                        style: theme.textTheme.labelLarge,
                      ),
                      Text(fact, style: theme.textTheme.titleMedium),
                    ],
                    const SizedBox(height: AppSpacing.large),
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.small,
                      children: [
                        if (_index > 0)
                          TextButton(
                            onPressed: () => setState(() => _index--),
                            child: Text(l.tourPrevious),
                          ),
                        FilledButton(
                          onPressed: () {
                            if (last) {
                              Navigator.of(context).pop();
                            } else {
                              setState(() => _index++);
                            }
                          },
                          child: Text(last ? l.tourFinish : l.tourNext),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
