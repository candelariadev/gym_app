import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Selectable label with its value at the end.
class GymValueChoice extends StatelessWidget {
  const GymValueChoice({
    super.key,
    required this.label,
    required this.value,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final String value;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ink = selected ? colors.onPrimaryFixed : colors.onSurface;
    final style = theme.textTheme.titleMedium?.copyWith(color: ink);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primaryFixed : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? colors.primaryFixed : colors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.small,
                vertical: AppSpacing.xSmall,
              ),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: style)),
                  const SizedBox(width: AppSpacing.xSmall),
                  Text(
                    value,
                    style: style?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
