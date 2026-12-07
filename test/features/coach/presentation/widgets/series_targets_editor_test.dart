import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/coach/domain/routine_builder_models.dart';
import 'package:gym_app/features/coach/presentation/widgets/series_targets_editor.dart';
import 'package:gym_app/features/workout/presentation/training_method_fields.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

void main() {
  test('el catálogo global completo tiene una configuración de series', () {
    expect(globalMethodFields, hasLength(42));
    expect(
      globalMethodFields.entries
          .where((entry) => entry.value.isEmpty)
          .map((entry) => entry.key),
      unorderedEquals(['ramping', 'wave_loading', 'ladder', 'false_pyramid']),
    );
  });

  testWidgets('prescribe los bloques y la pausa de Rest-pause', (tester) async {
    List<WorkoutMethodSetting>? saved;
    await tester.pumpWidget(
      _app(
        SeriesTargetMode.standard,
        (_) {},
        methodId: 'rest_pause',
        onSettings: (settings) => saved = settings,
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Repeticiones por bloque'),
      '8; 4; 2',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Pausa entre bloques'),
      '20',
    );
    await tester.tap(find.text('Aplicar series'));
    await tester.pumpAndSettle();
    expect(
      {for (final item in saved!) item.key: item.values},
      {
        'blockReps': ['8', '4', '2'],
        'intraRest': ['20'],
      },
    );
  });

  testWidgets('calcula la carga al escribir y al agregar series', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    List<WorkoutSetTarget>? saved;
    List<WorkoutMethodSetting>? savedSettings;
    await tester.pumpWidget(
      _app(
        SeriesTargetMode.ascending,
        (value) => saved = value,
        sets: 3,
        formula: TrainingLoadFormula.linearAscending,
        onSettings: (settings) => savedSettings = settings,
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    final starting = find.widgetWithText(TextFormField, 'Peso inicial');
    final increment = find.widgetWithText(
      TextFormField,
      'Incremento por serie',
    );
    await tester.enterText(starting, '50,5');
    await tester.enterText(increment, '0');
    await tester.tap(find.text('Aplicar series'));
    await tester.pump();
    expect(saved, isNull);
    expect(find.text('Ingresa un incremento mayor a 0.'), findsOneWidget);

    await tester.enterText(increment, '2,5');
    await tester.pumpAndSettle();

    final fields = find.widgetWithText(TextFormField, 'Carga pautada');
    expect(fields, findsNWidgets(3));
    expect(
      tester
          .widgetList<TextFormField>(fields)
          .map((field) => field.initialValue),
      ['50,5', '53', '55,5'],
    );
    await Scrollable.ensureVisible(tester.element(fields.last), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.enterText(fields.last, '51');
    await tester.tap(find.text('Aplicar series'));
    await tester.pump();
    expect(saved, isNull);
    expect(find.text('Supera la carga anterior.'), findsOneWidget);

    await tester.enterText(fields.last, '57');
    final addSet = find.text('Agregar serie');
    await tester.ensureVisible(addSet);
    await tester.tap(addSet);
    await tester.pumpAndSettle();
    expect(tester.widget<TextFormField>(fields.last).initialValue, '58');
    await tester.tap(find.text('Aplicar series'));
    await tester.pumpAndSettle();

    expect(saved!.map((target) => target.weightKg), [50.5, 53, 57, 58]);
    expect(saved!.map((target) => target.reps), [8, 8, 8, 8]);
    expect(
      {for (final item in savedSettings!) item.key: item.values},
      {
        'initialLoadKg': ['50.5'],
        'loadIncrementKg': ['2.5'],
      },
    );
  });

  testWidgets('recupera la base, el incremento y el ajuste manual guardado', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        SeriesTargetMode.ascending,
        (_) {},
        sets: 3,
        formula: TrainingLoadFormula.linearAscending,
        previousTargets: const [
          WorkoutSetTarget(reps: 8, weightKg: 40),
          WorkoutSetTarget(reps: 8, weightKg: 45),
          WorkoutSetTarget(reps: 8, weightKg: 52),
        ],
        previousSettings: const [
          WorkoutMethodSetting('initialLoadKg', ['40']),
          WorkoutMethodSetting('loadIncrementKg', ['5']),
        ],
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    final starting = find.widgetWithText(TextFormField, 'Peso inicial');
    final increment = find.widgetWithText(
      TextFormField,
      'Incremento por serie',
    );
    final fields = find.widgetWithText(TextFormField, 'Carga pautada');
    expect(tester.widget<TextFormField>(starting).controller!.text, '40');
    expect(tester.widget<TextFormField>(increment).controller!.text, '5');
    expect(tester.widget<TextFormField>(fields.last).initialValue, '52');

    await tester.enterText(increment, '6');
    await tester.pump();
    expect(
      tester
          .widgetList<TextFormField>(fields)
          .map((field) => field.initialValue),
      ['40', '46', '52'],
    );
  });

  testWidgets('separa las cargas y acepta pesos decimales con coma', (
    tester,
  ) async {
    List<WorkoutSetTarget>? saved;
    await tester.pumpWidget(
      _app(SeriesTargetMode.chains, (value) => saved = value),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    final base = find.widgetWithText(TextFormField, 'Carga base');
    final chains = find.widgetWithText(TextFormField, 'Peso de cadenas');
    await tester.enterText(base, '52,5');
    await tester.enterText(chains, '7,5');
    await tester.tap(find.text('Aplicar series'));
    await tester.pumpAndSettle();

    expect(saved!.single.weightKg, 52.5);
    expect(saved!.single.chainWeightKg, 7.5);
    expect(saved!.single.reps, 8);
  });

  testWidgets('calcula ondas completas al editar peso y repeticiones', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    List<WorkoutSetTarget>? saved;
    List<WorkoutMethodSetting>? settings;
    await tester.pumpWidget(
      _app(
        SeriesTargetMode.waves,
        (value) => saved = value,
        sets: 3,
        methodId: 'wave_loading',
        formula: TrainingLoadFormula.waveProgression,
        onSettings: (value) => settings = value,
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    final inputs = {
      'Peso inicial': '40',
      'Cambio de peso por serie': '5',
      'Cambio de peso entre ondas': '2,5',
      'Cambio de repeticiones por serie': '-2',
      'Número de ondas': '2',
    };
    for (final entry in inputs.entries) {
      final field = find.widgetWithText(TextFormField, entry.key);
      await tester.ensureVisible(field);
      await tester.enterText(field, entry.value);
      await tester.pumpAndSettle();
    }

    final weights = find.widgetWithText(TextFormField, 'Peso');
    expect(
      tester
          .widgetList<TextFormField>(weights)
          .map((field) => field.initialValue),
      ['40', '45', '50', '42,5', '47,5', '52,5'],
    );
    expect(find.text('Onda 2'), findsOneWidget);
    await tester.ensureVisible(weights.last);
    await tester.enterText(weights.last, '53');
    await tester.tap(find.text('Aplicar series'));
    await tester.pumpAndSettle();
    expect(saved!.map((target) => target.weightKg), [
      40,
      45,
      50,
      42.5,
      47.5,
      53,
    ]);
    expect(saved!.map((target) => target.reps), [8, 6, 4, 8, 6, 4]);
    expect(saved!.map((target) => target.waveNumber), [1, 1, 1, 2, 2, 2]);
    expect(settings!.singleWhere((item) => item.key == 'formulaWaves').values, [
      '2',
    ]);
  });

  testWidgets('calcula y guarda descargas dentro de cada serie', (
    tester,
  ) async {
    List<WorkoutSetTarget>? saved;
    List<WorkoutMethodSetting>? settings;
    await tester.pumpWidget(
      _app(
        SeriesTargetMode.standard,
        (value) => saved = value,
        sets: 2,
        methodId: 'stripping',
        formula: TrainingLoadFormula.repeatedDrops,
        onSettings: (value) => settings = value,
      ),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    for (final entry in {
      'Peso inicial': '40',
      'Reducción de peso por descarga': '5',
    }.entries) {
      final field = find.widgetWithText(TextFormField, entry.key);
      await tester.ensureVisible(field);
      await tester.enterText(field, entry.value);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Aplicar series'));
    await tester.pumpAndSettle();
    expect(saved!.map((target) => target.weightKg), [40, 40]);
    expect(settings!.singleWhere((item) => item.key == 'dropLoads').values, [
      '35.0',
      '30.0',
      '25.0',
    ]);
    expect(settings!.singleWhere((item) => item.key == 'dropBlocks').values, [
      '8',
      '8',
      '8',
    ]);
  });

  testWidgets('guarda una nueva onda con sus propias series', (tester) async {
    List<WorkoutSetTarget>? saved;
    await tester.pumpWidget(
      _app(SeriesTargetMode.waves, (value) => saved = value),
    );
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Agregar onda'));
    await tester.tap(find.text('Agregar onda'));
    await tester.pumpAndSettle();

    final reps = find.byType(TextFormField).at(2);
    await tester.ensureVisible(reps);
    await tester.enterText(reps, '6');
    await tester.tap(find.text('Aplicar series'));
    await tester.pumpAndSettle();

    expect(saved!.map((target) => target.waveNumber), [1, 2]);
    expect(saved!.map((target) => target.reps), [8, 6]);
  });
}

Widget _app(
  SeriesTargetMode mode,
  ValueChanged<List<WorkoutSetTarget>?> onSave, {
  int sets = 1,
  String? methodId,
  TrainingLoadFormula? formula,
  List<WorkoutSetTarget> previousTargets = const [],
  List<WorkoutMethodSetting> previousSettings = const [],
  ValueChanged<List<WorkoutMethodSetting>>? onSettings,
}) => MaterialApp(
  locale: const Locale('es'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        child: const Text('Abrir'),
        onPressed: () async {
          final result = await showModalBottomSheet<ExercisePrescription>(
            context: context,
            isScrollControlled: true,
            builder: (_) => SeriesTargetsEditor(
              mode: mode,
              loadFormula: formula,
              fields: globalMethodFields[methodId] ?? const [],
              exercise: RoutineExerciseDraft(
                exerciseId: 'squat',
                name: 'Sentadilla',
                focus: '',
                sets: sets,
                reps: 8,
                restSeconds: 60,
                trainingMethodId: methodId,
                seriesTargets: previousTargets,
                methodSettings: previousSettings,
              ),
            ),
          );
          onSave(result?.targets);
          if (result != null) onSettings?.call(result.settings);
        },
      ),
    ),
  ),
);
