import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/workout_exercise_metadata.dart';

class WorkoutExerciseMetadataCard extends StatelessWidget {
  const WorkoutExerciseMetadataCard({super.key, required this.metadata});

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
