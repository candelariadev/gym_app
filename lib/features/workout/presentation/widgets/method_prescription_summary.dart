import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart' show WorkoutMethodSetting;

import '../../../../l10n/app_localizations.dart';
import '../training_method_fields.dart';

class MethodPrescriptionSummary extends StatelessWidget {
  const MethodPrescriptionSummary({
    super.key,
    required this.methodId,
    required this.settings,
    required this.exerciseNames,
  });

  final String? methodId;
  final List<WorkoutMethodSetting> settings;
  final Map<String, String> exerciseNames;

  @override
  Widget build(BuildContext context) {
    final fields = globalMethodFields[methodId] ?? const [];
    final saved = {for (final setting in settings) setting.key: setting.values};
    if (!fields.any((field) => saved[field.name]?.isNotEmpty == true)) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return GymSurface(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.methodSettingsApplied, style: theme.textTheme.titleSmall),
          for (final field in fields)
            if (saved[field.name] case final values? when values.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.small),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(field.label(l10n), style: theme.textTheme.labelMedium),
                    Text(
                      _format(field, values, l10n),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  String _format(
    WorkoutMethodField field,
    List<String> values,
    AppLocalizations l10n,
  ) {
    if (field == WorkoutMethodField.totalMinutes) {
      return values
          .map((value) => '$value ${l10n.methodSettingMinutesUnit}')
          .join(' · ');
    }
    return switch (field.kind) {
      MethodFieldKind.seconds =>
        values
            .map((value) => '$value ${l10n.methodSettingSecondsUnit}')
            .join(' · '),
      MethodFieldKind.load ||
      MethodFieldKind.loads => values.map((value) => '$value kg').join(' · '),
      MethodFieldKind.rating => values.map((value) => '$value/10').join(' · '),
      MethodFieldKind.exercise =>
        exerciseNames[values.single] ?? l10n.metricUnavailable,
      MethodFieldKind.lines =>
        values.indexed
            .map((entry) => '${entry.$1 + 1}. ${entry.$2}')
            .join('\n'),
      _ => values.join(' · '),
    };
  }
}
