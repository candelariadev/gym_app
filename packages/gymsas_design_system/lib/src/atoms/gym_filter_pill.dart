import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Rounded filter. With [onRemoved] it shows an applied filter and its X.
class GymFilterPill extends StatelessWidget {
  const GymFilterPill({
    super.key,
    required this.label,
    required bool this.selected,
    required VoidCallback this.onPressed,
  }) : onRemoved = null,
       removeLabel = null;

  const GymFilterPill.removable({
    super.key,
    required this.label,
    required String this.removeLabel,
    required VoidCallback this.onRemoved,
  }) : selected = null,
       onPressed = null;

  final String label;
  final String? removeLabel;
  final bool? selected;
  final VoidCallback? onPressed;
  final VoidCallback? onRemoved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (fill, ink, border) = onRemoved != null
        ? (
            colors.primaryContainer,
            colors.onPrimaryContainer,
            colors.primaryContainer,
          )
        : selected!
        ? (colors.primary, colors.onPrimary, colors.primary)
        : (colors.surface, colors.onSurface, colors.outlineVariant);
    return Semantics(
      button: true,
      selected: selected,
      label: removeLabel ?? label,
      excludeSemantics: true,
      onTap: onRemoved ?? onPressed,
      child: Material(
        color: fill,
        shape: StadiumBorder(side: BorderSide(color: border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onRemoved ?? onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
                vertical: AppSpacing.xSmall,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: ink,
                        letterSpacing: 0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (onRemoved != null) ...[
                    const SizedBox(width: AppSpacing.xSmall),
                    Icon(Icons.close_rounded, size: 18, color: ink),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
