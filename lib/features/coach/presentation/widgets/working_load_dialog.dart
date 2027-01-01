import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';

class WorkingLoadDialog extends StatefulWidget {
  const WorkingLoadDialog({
    super.key,
    required this.calculations,
    required this.count,
    required this.fixed,
  });
  final RoutineCalculations calculations;
  final int count;
  final bool fixed;

  @override
  State<WorkingLoadDialog> createState() => _WorkingLoadDialogState();
}

class _WorkingLoadDialogState extends State<WorkingLoadDialog> {
  final _reference = TextEditingController();
  final _percent = TextEditingController();
  final _step = TextEditingController(text: '0');
  bool _loading = false;
  String? _error;
  bool get _canVary => !widget.fixed && widget.count > 1;

  @override
  void dispose() {
    _reference.dispose();
    _percent.dispose();
    _step.dispose();
    super.dispose();
  }

  double? _read(TextEditingController controller) =>
      double.tryParse(controller.text.trim().replaceAll(',', '.'));

  Future<void> _calculate() async {
    if (_loading) return;
    final strings = AppLocalizations.of(context);
    final reference = _read(_reference),
        percent = _read(_percent),
        step = _canVary ? _read(_step) : 0.0;
    if (reference == null ||
        !reference.isFinite ||
        reference <= 0 ||
        reference > 10000 ||
        percent == null ||
        !percent.isFinite ||
        percent <= 0 ||
        step == null ||
        !step.isFinite) {
      setState(() => _error = strings.routineCalcRange);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      final weights = await widget.calculations.workingLoads(
        reference,
        percent,
        step,
        widget.count,
      );
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, weights);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error is ArgumentError
              ? strings.routineCalcRange
              : strings.routineCalcLoadError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    Widget field(
      String label,
      TextEditingController controller, {
      String? unit,
      bool signed = false,
    }) => TextField(
      controller: controller,
      enabled: !_loading,
      keyboardType: TextInputType.numberWithOptions(
        decimal: true,
        signed: signed,
      ),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      decoration: InputDecoration(labelText: label, suffixText: unit),
    );
    return AlertDialog(
      title: Text(strings.routineCalcLoad),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          field(strings.routineCalcReference, _reference, unit: 'kg'),
          const SizedBox(height: AppSpacing.small),
          field(strings.routineCalcPercent, _percent, unit: '%'),
          if (_canVary) ...[
            const SizedBox(height: AppSpacing.small),
            field(strings.routineCalcStep, _step, signed: true),
            Text(
              strings.routineCalcHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (_error case final message?)
            Text(
              message,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: _loading ? null : _calculate,
          child: _loading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(strings.routineCalcSubmit),
        ),
      ],
    );
  }
}
