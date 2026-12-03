import 'package:flutter/material.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../../../l10n/app_localizations.dart';

class TrainingMethodEditor extends StatefulWidget {
  const TrainingMethodEditor({super.key, required this.save, this.original});

  final SaveTrainingMethod save;
  final TrainingMethod? original;

  @override
  State<TrainingMethodEditor> createState() => _TrainingMethodEditorState();
}

class _TrainingMethodEditorState extends State<TrainingMethodEditor> {
  final _form = GlobalKey<FormState>();
  final _values = {'es': <String, String>{}, 'en': <String, String>{}};
  bool _saving = false;
  bool _conflict = false;
  bool _failed = false;

  TrainingMethodText _language(String language) {
    final values = _values[language]!;
    return (
      name: values['name']!,
      description: values['description']!,
      methodology: values['methodology']!,
    );
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    _form.currentState!.save();
    setState(() {
      _saving = true;
      _failed = false;
      _conflict = false;
    });

    try {
      final method = await widget.save(
        TrainingMethodDraft(es: _language('es'), en: _language('en')),
        original: widget.original,
      );
      if (mounted) Navigator.of(context).pop(method);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
        _conflict =
            error is GraphQlException &&
            error.errors.any((item) => item.extensions['httpStatus'] == 409);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final customizesBase =
        widget.original != null && widget.original!.version == null;
    final title = widget.original == null
        ? l10n.trainingAddMethod
        : customizesBase
        ? l10n.trainingCustomizeMethod
        : l10n.trainingEditMethod;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.medium),
              children: [
                if (customizesBase) ...[
                  Text(l10n.trainingCustomizeMethodHint),
                  const SizedBox(height: AppSpacing.medium),
                ],
                _languageFields('es', l10n.trainingMethodSpanish),
                const SizedBox(height: AppSpacing.medium),
                _languageFields('en', l10n.trainingMethodEnglish),
                if (_failed) ...[
                  const SizedBox(height: AppSpacing.small),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _conflict
                          ? l10n.trainingMethodEditConflict
                          : l10n.trainingMethodSaveFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.medium),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(
                    _saving
                        ? l10n.trainingMethodSaving
                        : l10n.trainingMethodSaveAndUse,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _languageFields(String language, String title) {
    final l10n = AppLocalizations.of(context);
    final method = widget.original;
    final fields = [
      (
        key: 'name',
        label: l10n.trainingMethodName,
        initial: method?.name(language),
        lines: 1,
        limit: 100,
      ),
      (
        key: 'description',
        label: l10n.trainingMethodDescription,
        initial: method?.description(language),
        lines: 2,
        limit: 300,
      ),
      (
        key: 'methodology',
        label: l10n.trainingMethodHowTo,
        initial: method?.methodology(language),
        lines: 3,
        limit: 600,
      ),
    ];
    return GymSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          for (final field in fields) ...[
            const SizedBox(height: AppSpacing.small),
            TextFormField(
              key: ValueKey('training-$language-${field.key}'),
              initialValue: field.initial,
              readOnly: _saving,
              maxLines: field.lines,
              maxLength: field.limit,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: InputDecoration(
                labelText: field.label,
                alignLabelWithHint: field.lines > 1,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.trainingMethodFieldRequired
                  : null,
              onSaved: (value) => _values[language]![field.key] = value!.trim(),
            ),
          ],
        ],
      ),
    );
  }
}
