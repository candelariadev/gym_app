import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';
import 'training_method_scope.dart';

class TrainingMethodCaption extends StatefulWidget {
  const TrainingMethodCaption({
    super.key,
    required this.methodId,
    this.afterDetails,
  });

  final String methodId;
  final Widget Function(TrainingMethod?)? afterDetails;

  @override
  State<TrainingMethodCaption> createState() => _TrainingMethodCaptionState();
}

class _TrainingMethodCaptionState extends State<TrainingMethodCaption> {
  LoadTrainingMethods? _load;
  Future<List<TrainingMethod>>? _methods;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final load = TrainingMethodScope.maybeOf(context)?.load;
    if (_load != load) {
      _load = load;
      _methods = load?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final future = _methods;
    if (future == null) {
      return widget.afterDetails?.call(null) ?? const SizedBox.shrink();
    }
    return FutureBuilder(
      future: future,
      builder: (context, snapshot) {
        final entries = snapshot.data;
        if (entries == null && !snapshot.hasError) {
          return const SizedBox.shrink();
        }
        final method = entries
            ?.where((item) => item.id == widget.methodId)
            .firstOrNull;
        final theme = Theme.of(context);
        if (method == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).trainingMethodUnavailable,
                style: theme.textTheme.bodySmall,
              ),
              if (widget.afterDetails case final build?) build(null),
            ],
          );
        }
        final language = Localizations.localeOf(context).languageCode;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(method.name(language), style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xSmall),
            TrainingMethodDetails(method: method),
            if (widget.afterDetails case final build?) build(method),
          ],
        );
      },
    );
  }
}

class TrainingMethodDetails extends StatelessWidget {
  const TrainingMethodDetails({super.key, required this.method});

  final TrainingMethod method;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final steps = method.methodology(language);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(method.description(language), style: theme.bodySmall),
        if (steps != null && steps.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xSmall),
          Text(
            l10n.trainingMethodHowTo,
            style: theme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(steps, style: theme.bodySmall),
        ],
      ],
    );
  }
}
