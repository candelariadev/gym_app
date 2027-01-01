import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';

class RoutineVolumePage extends StatefulWidget {
  const RoutineVolumePage({super.key, required this.load});
  final Future<PlannedVolume> Function() load;
  @override
  State<RoutineVolumePage> createState() => _VolumeState();
}

class _VolumeState extends State<RoutineVolumePage> {
  late Future<PlannedVolume> _data = widget.load();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final format = NumberFormat(
      '0.##',
      Localizations.localeOf(context).languageCode,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.routineCalcVolume)),
      body: SafeArea(
        child: _LoadView(
          request: _data,
          retry: () => setState(() => _data = widget.load()),
          content: (PlannedVolume volume) => ListView(
            padding: const EdgeInsets.all(AppSpacing.medium),
            children: [
              Text(
                l.routineCalcVolumeHint,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.medium),
              for (final item in volume.muscles.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.routineCalcMuscle(item.key)),
                  subtitle: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: item.value / volume.muscles.values.first,
                        borderRadius: BorderRadius.circular(4),
                        minHeight: 4,
                      ),
                    ),
                  ),
                  trailing: Text(
                    format.format(item.value),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              if (volume.unweightedSets > 0)
                Text(l.routineCalcUnknown(volume.unweightedSets)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadView<T> extends StatelessWidget {
  const _LoadView({
    required this.request,
    required this.retry,
    required this.content,
  });
  final Future<T> request;
  final VoidCallback retry;
  final Widget Function(T) content;
  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: request,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.medium),
            child: CircularProgressIndicator(),
          ),
        );
      }
      if (snapshot.hasError || !snapshot.hasData) {
        final l = AppLocalizations.of(context);
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.routineCalcLoadError),
                TextButton(onPressed: retry, child: Text(l.routineCalcRetry)),
              ],
            ),
          ),
        );
      }
      return content(snapshot.requireData);
    },
  );
}
