import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';

class MeasurementSummary extends StatelessWidget {
  const MeasurementSummary({
    super.key,
    required this.entries,
    required this.onOpen,
    required this.onRegister,
  });
  final List<BodyEntry> entries;
  final ValueChanged<DateTime> onOpen;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = NumberFormat('0.##', locale);
    final date = DateFormat.MMMd(locale);
    final theme = Theme.of(context).textTheme;
    final sorted = entries.toList()..sort((a, b) => b.date.compareTo(a.date));
    if (sorted.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.medium),
        children: [
          GymSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.bodyEmptyMonth, style: theme.titleMedium),
                const SizedBox(height: AppSpacing.small),
                TextButton.icon(
                  onPressed: onRegister,
                  icon: const Icon(Icons.add),
                  label: Text(l.bodyOpenMetrics),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final last = sorted.first;
    final first = sorted.last;
    String delta(double value) {
      final rounded = (value * 100).round() / 100;
      return '${rounded > 0 ? '+' : ''}${number.format(rounded)}';
    }

    Widget metric(String name, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(name)),
          Text(value, style: theme.titleSmall),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.medium),
      children: [
        GymSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.bodyMonthChange, style: theme.titleLarge),
              const SizedBox(height: AppSpacing.xSmall),
              if (sorted.length == 1)
                Text(l.bodyFirstRecord)
              else ...[
                Text(
                  l.bodyComparisonDates(
                    date.format(first.date),
                    date.format(last.date),
                  ),
                  style: theme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.small),
                metric(
                  l.bodySummaryWeight,
                  '${delta(last.weightKg - first.weightKg)} kg',
                ),
                if (first.protocol == last.protocol &&
                    first.fatPercent != null &&
                    last.fatPercent != null)
                  metric(
                    l.bodyFatShort,
                    l.bodyPoints(delta(last.fatPercent! - first.fatPercent!)),
                  ),
                for (final fold in last.folds.entries)
                  if (first.folds[fold.key] case final baseline?)
                    metric(
                      l.bodySite(fold.key),
                      '${delta(fold.value - baseline)} mm',
                    ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.large),
        Text(l.bodyRecords, style: theme.titleMedium),
        for (final e in sorted)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(date.format(e.date)),
            subtitle: Text(
              l.bodyRecordSummary(
                number.format(e.weightKg),
                e.fatPercent == null
                    ? l.bodyNoEstimate
                    : l.bodyEstimated(number.format(e.fatPercent)),
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpen(e.date),
          ),
      ],
    );
  }
}
