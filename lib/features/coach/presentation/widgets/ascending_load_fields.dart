import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../../../l10n/app_localizations.dart';

class AscendingLoadFields extends StatelessWidget {
  const AscendingLoadFields({
    super.key,
    required this.initial,
    required this.increment,
    required this.onChanged,
    required this.validateInitial,
    required this.validateIncrement,
  });

  final TextEditingController initial;
  final TextEditingController increment;
  final VoidCallback onChanged;
  final FormFieldValidator<String> validateInitial;
  final FormFieldValidator<String> validateIncrement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    return GymSurface(
      padding: const EdgeInsets.all(AppSpacing.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.seriesAscendingHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.small),
          TextFormField(
            controller: initial,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            keyboardType: keyboard,
            decoration: InputDecoration(
              labelText: l10n.seriesAscendingInitial,
              suffixText: 'kg',
            ),
            validator: validateInitial,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppSpacing.small),
          TextFormField(
            controller: increment,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            keyboardType: keyboard,
            decoration: InputDecoration(
              labelText: l10n.seriesAscendingIncrement,
              suffixText: 'kg',
            ),
            validator: validateIncrement,
            onChanged: (_) => onChanged(),
          ),
        ],
      ),
    );
  }
}
