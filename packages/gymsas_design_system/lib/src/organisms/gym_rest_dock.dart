import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Barra fija de la sesión: cuenta el descanso, avisa cuando termina y ofrece
/// una sola acción principal en cada momento.
class GymRestDock extends StatelessWidget {
  /// Serie en curso.
  const GymRestDock.working({
    super.key,
    required String caption,
    required String actionLabel,
    required VoidCallback? onAction,
  }) : _phase = _RestPhase.working,
       _caption = caption,
       _headline = '',
       _detail = null,
       _load = null,
       _actionLabel = actionLabel,
       _onAction = onAction,
       _controls = null,
       _progress = 0,
       soundEnabled = true,
       soundLabel = '',
       onToggleSound = null;

  /// Descanso en marcha. [progress] es la parte que queda, de 1 a 0.
  const GymRestDock.resting({
    super.key,
    required String caption,
    required String time,
    required String nextLabel,
    required GymRestControls controls,
    required double progress,
    required this.soundEnabled,
    required this.soundLabel,
    required this.onToggleSound,
    String? load,
  }) : _phase = _RestPhase.resting,
       _caption = caption,
       _headline = time,
       _detail = nextLabel,
       _load = load,
       _actionLabel = '',
       _onAction = null,
       _controls = controls,
       _progress = progress;

  /// Descanso agotado. Permanece hasta que la persona empieza la serie.
  const GymRestDock.finished({
    super.key,
    required String caption,
    required String headline,
    required String actionLabel,
    required VoidCallback onAction,
    required this.soundEnabled,
    required this.soundLabel,
    required this.onToggleSound,
    String? detail,
  }) : _phase = _RestPhase.finished,
       _caption = caption,
       _headline = headline,
       _detail = detail,
       _load = null,
       _actionLabel = actionLabel,
       _onAction = onAction,
       _controls = null,
       _progress = 0;

  final _RestPhase _phase;
  final String _caption;
  final String _headline;
  final String? _detail;
  final String? _load;
  final String _actionLabel;
  final VoidCallback? _onAction;
  final GymRestControls? _controls;
  final double _progress;
  final bool soundEnabled;
  final String soundLabel;
  final VoidCallback? onToggleSound;

  static const _radius = BorderRadius.vertical(top: Radius.circular(26));

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final finished = _phase == _RestPhase.finished;
    final still = MediaQuery.disableAnimationsOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: .14),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Material(
        color: finished ? colors.primaryFixed : colors.surface,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: AnimatedSize(
            duration: still ? Duration.zero : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: switch (_phase) {
              _RestPhase.working => _working(context),
              _RestPhase.resting => _resting(context, still),
              _RestPhase.finished => _finished(context),
            },
          ),
        ),
      ),
    );
  }

  Widget _soundButton(Color color) => IconButton(
    onPressed: onToggleSound,
    tooltip: soundLabel,
    color: color,
    icon: Icon(
      soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
    ),
  );

  Widget _working(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, AppSpacing.medium),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _caption,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          ElevatedButton(onPressed: _onAction, child: Text(_actionLabel)),
        ],
      ),
    );
  }

  Widget _resting(BuildContext context, bool still) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controls = _controls!;
    final quiet = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      foregroundColor: colors.onSurface,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: _progress.clamp(0, 1)),
          duration: still ? Duration.zero : const Duration(milliseconds: 300),
          builder: (context, value, _) => ExcludeSemantics(
            child: LinearProgressIndicator(
              value: value,
              minHeight: 10,
              color: colors.primary,
              backgroundColor: colors.primaryContainer,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, AppSpacing.medium),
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
                          _caption,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Semantics(
                          label: controls.timeSemantics,
                          excludeSemantics: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              _headline,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                fontSize: 68,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -2,
                                color: colors.onSurface,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _soundButton(colors.onSurface),
                        Text(
                          _detail!,
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (_load case final load?)
                          Text(
                            load,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: controls.onLess,
                      style: quiet,
                      child: Text(
                        controls.lessLabel,
                        semanticsLabel: controls.lessSemantics,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: controls.onMore,
                      style: quiet,
                      child: Text(
                        controls.moreLabel,
                        semanticsLabel: controls.moreSemantics,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      onPressed: controls.onSkip,
                      style: quiet.copyWith(
                        backgroundColor: WidgetStatePropertyAll(
                          colors.primaryContainer,
                        ),
                        foregroundColor: WidgetStatePropertyAll(
                          colors.onPrimaryContainer,
                        ),
                        side: const WidgetStatePropertyAll(BorderSide.none),
                      ),
                      child: Text(controls.skipLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _finished(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = colors.onPrimaryFixed;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, AppSpacing.medium),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _caption,
                  style: theme.textTheme.titleSmall?.copyWith(color: ink),
                ),
              ),
              _soundButton(ink),
            ],
          ),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                _headline,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 52,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  color: ink,
                ),
              ),
            ),
          ),
          if (_detail case final detail?) ...[
            const SizedBox(height: 4),
            Text(
              detail,
              style: theme.textTheme.titleMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _onAction,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(64),
              backgroundColor: ink,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: theme.textTheme.titleMedium?.copyWith(
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: Text(_actionLabel),
          ),
        ],
      ),
    );
  }
}

enum _RestPhase { working, resting, finished }

/// Controles del descanso en marcha, con sus textos ya traducidos.
class GymRestControls {
  const GymRestControls({
    required this.timeSemantics,
    required this.lessLabel,
    required this.lessSemantics,
    required this.onLess,
    required this.moreLabel,
    required this.moreSemantics,
    required this.onMore,
    required this.skipLabel,
    required this.onSkip,
  });

  final String timeSemantics;
  final String lessLabel;
  final String lessSemantics;
  final VoidCallback onLess;
  final String moreLabel;
  final String moreSemantics;
  final VoidCallback onMore;
  final String skipLabel;
  final VoidCallback onSkip;
}
