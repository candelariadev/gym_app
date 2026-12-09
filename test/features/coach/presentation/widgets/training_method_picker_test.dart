import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/coach/presentation/widgets/training_method_picker.dart';
import 'package:gym_app/features/workout/presentation/widgets/training_method_scope.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

void main() {
  const method = TrainingMethod(
    id: 'rest_pause',
    nameEs: 'Pausa breve',
    nameEn: 'Rest-pause',
    descriptionEs: 'Descansa dentro de la serie.',
    descriptionEn: 'Rest within the set.',
    methodologyEs: 'Pausa y continúa con el mismo peso.',
    methodologyEn: 'Pause and continue at the same weight.',
  );

  for (final language in ['es', 'en']) {
    testWidgets('selects and removes a training method in $language', (
      tester,
    ) async {
      String? selected;
      Future<List<TrainingMethod>> load() async => [method];

      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TrainingMethodScope(
            load: load,
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => TrainingMethodPicker(
                  methodId: selected,
                  onChanged: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final choose = language == 'es'
          ? 'Método de entrenamiento (opcional)'
          : 'Training method (optional)';
      final change = language == 'es' ? 'Cambiar método' : 'Change method';
      final remove = language == 'es' ? 'Quitar método' : 'Remove method';
      final howTo = language == 'es' ? 'Cómo hacerlo' : 'How to do it';
      await tester.tap(find.text(choose));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.add), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      await tester.enterText(find.byType(TextField), method.name(language));
      await tester.pumpAndSettle();
      expect(find.text(method.description(language)), findsOneWidget);
      expect(find.text(howTo), findsOneWidget);
      expect(find.text(method.methodology(language)!), findsOneWidget);
      await tester.tap(find.widgetWithText(ListTile, method.name(language)));
      await tester.pumpAndSettle();
      expect(selected, method.id);
      expect(find.text(method.name(language)), findsOneWidget);
      expect(find.text(method.methodology(language)!), findsOneWidget);

      await tester.tap(find.text(change));
      await tester.pumpAndSettle();
      await tester.tap(find.text(remove));
      await tester.pumpAndSettle();
      expect(selected, isNull);
      expect(find.text(choose), findsOneWidget);
    });
  }

  testWidgets(
    'a gym trainer can customize a base method and create a new one',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var catalog = [method];
      String? selected;
      TrainingMethod? previous;
      Future<TrainingMethod> save(
        TrainingMethodDraft draft, {
        TrainingMethod? original,
      }) async {
        previous = original;
        final saved = TrainingMethod(
          id: original?.id ?? 'custom_fixture',
          nameEs: draft.es.name,
          nameEn: draft.en.name,
          descriptionEs: draft.es.description,
          descriptionEn: draft.en.description,
          methodologyEs: draft.es.methodology,
          methodologyEn: draft.en.methodology,
          version: (original?.version ?? 0) + 1,
        );
        catalog = [...catalog.where((entry) => entry.id != saved.id), saved];
        return saved;
      }

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TrainingMethodScope(
            load: () async => catalog,
            saveForCurrentTrainer: () => save,
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => TrainingMethodPicker(
                  methodId: selected,
                  onChanged: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Método de entrenamiento (opcional)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Personalizar método'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('training-es-methodology')),
        'Pauta del gimnasio.',
      );
      await tester.tap(find.text('Guardar y usar'));
      await tester.pumpAndSettle();
      expect(previous, same(method));
      expect(selected, method.id);
      expect(find.text('Pauta del gimnasio.'), findsOneWidget);

      await tester.tap(find.text('Cambiar método'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Editar método'), findsOneWidget);
      await tester.tap(find.text('Agregar método'));
      await tester.pumpAndSettle();
      for (final language in ['es', 'en']) {
        for (final entry in {
          'name': 'Personal $language',
          'description': 'Descripción $language',
          'methodology': 'Pasos $language',
        }.entries) {
          await tester.enterText(
            find.byKey(ValueKey('training-$language-${entry.key}')),
            entry.value,
          );
        }
      }
      await tester.tap(find.text('Guardar y usar'));
      await tester.pumpAndSettle();
      expect(previous, isNull);
      expect(selected, 'custom_fixture');
      expect(find.text('Pasos es'), findsOneWidget);
    },
  );
}
