import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../../core/branding/tenant_branding_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/workout_session_store.dart';
import '../../domain/workout_session_data.dart';

/// Cabecera fija de la sesión: día, avance y salida.
class WorkoutSessionHeader extends StatelessWidget {
  const WorkoutSessionHeader({
    super.key,
    required this.store,
    required this.onBack,
    required this.onPause,
    required this.onFinish,
  });

  final WorkoutSessionStore store;
  final VoidCallback onBack;
  final VoidCallback? onPause;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final session = store.session;
    final completed = store.completedSetsCount;
    final total = store.totalSetsCount;
    final elapsed = store.elapsedSessionDuration;
    final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    final caption = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                tooltip: l10n.commonBack,
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.dayTitle ??
                          (session.routineName.isEmpty
                              ? l10n.workoutDayFallback
                              : session.routineName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      TenantBrandingScope.of(context).brandName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onPause,
                tooltip: l10n.pauseSessionAction,
                icon: const Icon(Icons.pause_rounded, size: 28),
              ),
              TextButton(
                onPressed: onFinish,
                child: Text(
                  l10n.finishWorkoutShortAction,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: total == 0 ? 0 : completed / total,
                minHeight: 6,
                borderRadius: BorderRadius.circular(6),
                semanticsLabel: l10n.progressSets,
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.sessionSetsValue(completed, total),
                      style: caption,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      l10n.sessionElapsedValue('$minutes:$seconds'),
                      textAlign: TextAlign.end,
                      style: caption,
                    ),
                  ),
                ],
              ),
              if (store.saveFailed)
                Text(
                  l10n.progressSaveError,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.error,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    // La cabecera es fija: con texto muy grande dejaría sin sitio a las series.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: header,
    );
  }
}

/// Resto de ejercicios de la sesión. Tocar uno lo abre.
class WorkoutExerciseList extends StatelessWidget {
  const WorkoutExerciseList({
    super.key,
    required this.title,
    required this.session,
    required this.indexes,
    required this.onTap,
  });

  final String title;
  final WorkoutSessionData session;
  final List<int> indexes;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    if (indexes.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.large),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        for (final index in indexes)
          InkWell(
            onTap: () => onTap(index),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      session.exercises[index].name,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Text(
                    '${session.exercises[index].seriesCount} × ${session.exercises[index].repetitionRange}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
