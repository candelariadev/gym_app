import 'package:flutter/material.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';
import '../pages/coach_create_routine_page.dart';

class RoutineManagementActions extends StatefulWidget {
  const RoutineManagementActions({
    super.key,
    required this.workout,
    required this.management,
    required this.onChanged,
  });

  final Workout workout;
  final WorkoutManagementPort management;
  final VoidCallback onChanged;

  @override
  State<RoutineManagementActions> createState() =>
      _RoutineManagementActionsState();
}

class _RoutineManagementActionsState extends State<RoutineManagementActions> {
  bool _deleting = false;

  Future<void> _edit() async {
    final changed = await Navigator.of(context).pushNamed<bool>(
      CoachCreateRoutinePage.routeName,
      arguments: widget.workout,
    );
    if (changed == true && mounted) widget.onChanged();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteRoutineAction),
        content: Text(l10n.deleteRoutineDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              MaterialLocalizations.of(dialogContext).cancelButtonLabel,
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteRoutineAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await widget.management.deleteWorkout(
        widget.workout.routineId,
        widget.workout.version,
      );
      if (!mounted) return;
      _message(l10n.routineDeleted);
      widget.onChanged();
    } on WorkoutException catch (error) {
      if (mounted) {
        _message(
          error.code == WorkoutErrorCode.conflict
              ? l10n.routineAssignmentConflict
              : l10n.routineManagementError,
        );
      }
    } on Object {
      if (mounted) _message(l10n.routineManagementError);
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  void _message(String label) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.editRoutineAction,
          onPressed: _deleting ? null : _edit,
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: l10n.deleteRoutineAction,
          onPressed: _deleting ? null : _delete,
          color: Theme.of(context).colorScheme.error,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }
}
