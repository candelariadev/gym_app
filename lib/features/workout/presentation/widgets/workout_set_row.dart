import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/workout_session_store.dart';

String formatLoad(double value, String locale) =>
    NumberFormat('0.###', locale).format(value);

/// Serie en una sola línea: carga, repeticiones y marca de terminada. Los
/// valores propuestos se muestran atenuados hasta que se confirman o cambian.
class WorkoutSetRow extends StatefulWidget {
  const WorkoutSetRow({
    super.key,
    required this.number,
    required this.isCompleted,
    required this.isCurrent,
    required this.weight,
    required this.chainWeight,
    required this.repetitions,
    required this.suggestion,
    required this.showChains,
    required this.onWeightChanged,
    required this.onChainWeightChanged,
    required this.onRepetitionsChanged,
    required this.onChainValidityChanged,
    required this.onToggle,
  });

  final int number;
  final bool isCompleted;
  final bool isCurrent;
  final double? weight;
  final double? chainWeight;
  final int? repetitions;
  final WorkoutSetSuggestion suggestion;
  final bool showChains;
  final ValueChanged<String> onWeightChanged;
  final ValueChanged<String> onChainWeightChanged;
  final ValueChanged<String> onRepetitionsChanged;
  final ValueChanged<bool> onChainValidityChanged;
  final VoidCallback onToggle;

  @override
  State<WorkoutSetRow> createState() => _WorkoutSetRowState();
}

class _WorkoutSetRowState extends State<WorkoutSetRow> {
  final _weight = TextEditingController();
  final _chains = TextEditingController();
  final _repetitions = TextEditingController();
  String? _locale;

  bool get _invalidChains {
    final raw = _chains.text.trim();
    final value = _parse(raw);
    return raw.isNotEmpty &&
        (value == null || !value.isFinite || value < 0 || value > 10000);
  }

  static double? _parse(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', '.'));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _locale = AppLocalizations.of(context).localeName;
    _sync();
  }

  @override
  void didUpdateWidget(WorkoutSetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sólo cambios que no vienen del teclado: confirmar una serie propuesta o
    // usar los valores anteriores.
    if (oldWidget.weight != widget.weight ||
        oldWidget.chainWeight != widget.chainWeight ||
        oldWidget.repetitions != widget.repetitions) {
      _sync();
    }
  }

  void _sync() {
    _write(_weight, widget.weight);
    if (!_invalidChains) _write(_chains, widget.chainWeight);
    _write(_repetitions, widget.repetitions?.toDouble());
  }

  void _write(TextEditingController controller, double? value) {
    if (_parse(controller.text) == value) return;
    controller.text = value == null ? '' : formatLoad(value, _locale!);
  }

  @override
  void dispose() {
    _weight.dispose();
    _chains.dispose();
    _repetitions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final suggestion = widget.suggestion;
    final row = widget.number - 1;
    String? load(double? value) =>
        value == null ? null : formatLoad(value, l10n.localeName);

    // Con texto grande la serie, la carga y las repeticiones no caben juntas.
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 12;
    final label = Text(
      l10n.setLabel(widget.number),
      style: theme.textTheme.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.only(left: 14),
      decoration: BoxDecoration(
        color: widget.isCompleted
            ? colors.tertiary.withValues(alpha: .1)
            : widget.isCurrent
            ? colors.surface
            : null,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: widget.isCurrent ? 1.6 : 1,
          color: widget.isCurrent
              ? colors.primary
              : widget.isCompleted
              ? Colors.transparent
              : colors.outlineVariant,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (largeText)
            Padding(padding: const EdgeInsets.only(top: 10), child: label),
          Row(
            children: [
              if (!largeText) Expanded(flex: 4, child: label),
              Expanded(
                flex: 5,
                child: _MetricField(
                  key: ValueKey('set-$row-weight'),
                  controller: _weight,
                  semanticsLabel: widget.showChains
                      ? l10n.seriesBaseWeightLabel
                      : l10n.weightLabel,
                  unit: l10n.weightUnitShort,
                  hint: load(suggestion.weightKg),
                  decimal: true,
                  onChanged: widget.onWeightChanged,
                ),
              ),
              Expanded(
                flex: 5,
                child: _MetricField(
                  key: ValueKey('set-$row-reps'),
                  controller: _repetitions,
                  semanticsLabel: l10n.repsLabel,
                  unit: l10n.repsUnitShort,
                  hint: suggestion.reps?.toString(),
                  onChanged: widget.onRepetitionsChanged,
                ),
              ),
              IconButton(
                key: ValueKey('set-$row-done'),
                onPressed: _invalidChains ? null : widget.onToggle,
                isSelected: widget.isCompleted,
                tooltip: widget.isCompleted
                    ? l10n.setCompletedStatus
                    : l10n.completeSetAction,
                iconSize: 32,
                color: colors.outline,
                icon: const Icon(Icons.circle_outlined),
                selectedIcon: Icon(
                  Icons.check_circle_rounded,
                  color: colors.tertiary,
                ),
              ),
            ],
          ),
          if (widget.showChains)
            Padding(
              padding: const EdgeInsets.only(right: 14, bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.seriesChainWeightLabel,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: _MetricField(
                      key: ValueKey('set-$row-chains'),
                      controller: _chains,
                      semanticsLabel: l10n.seriesChainWeightLabel,
                      unit: l10n.weightUnitShort,
                      hint: load(suggestion.chainWeightKg),
                      decimal: true,
                      onChanged: (raw) {
                        widget.onChainWeightChanged(raw);
                        widget.onChainValidityChanged(!_invalidChains);
                        setState(() {});
                      },
                    ),
                  ),
                ],
              ),
            ),
          if (widget.showChains && _invalidChains)
            Padding(
              padding: const EdgeInsets.only(right: 14, bottom: 10),
              child: Text(
                l10n.seriesTargetInvalidLoad,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricField extends StatelessWidget {
  const _MetricField({
    super.key,
    required this.controller,
    required this.semanticsLabel,
    required this.unit,
    required this.hint,
    required this.onChanged,
    this.decimal = false,
  });

  final TextEditingController controller;
  final String semanticsLabel;
  final String unit;
  final String? hint;
  final ValueChanged<String> onChanged;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final number = theme.textTheme.titleMedium?.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w800,
      color: colors.onSurface,
    );
    const none = OutlineInputBorder(borderSide: BorderSide.none);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            label: semanticsLabel,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: TextInputType.numberWithOptions(decimal: decimal),
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.end,
              style: number,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: none,
                enabledBorder: none,
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: colors.primary, width: 2),
                ),
                hintText: hint ?? '–',
                hintStyle: number?.copyWith(
                  color: colors.onSurfaceVariant.withValues(alpha: .75),
                ),
                contentPadding: const EdgeInsets.fromLTRB(2, 14, 2, 14),
              ),
            ),
          ),
        ),
        const SizedBox(width: 3),
        ExcludeSemantics(
          child: Text(
            unit,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
