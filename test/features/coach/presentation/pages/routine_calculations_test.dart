import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/coach/presentation/pages/coach_create_routine_page.dart';
import 'package:gym_app/features/coach/presentation/pages/coach_exercise_library_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

class _Exercises extends Fake implements ExerciseCatalogRepository {}

class _Server implements GraphQlClient {
  final calls = <String>[];
  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    if (document.contains('routineWorkingLoads')) {
      calls.add('load');
      expect(variables, {
        'kg': 100.0,
        'percent': 82.5,
        'step': -2.5,
        'sets': 3,
      });
      return {
        'routineWorkingLoads': [82.5, 80.0, 77.5],
      };
    }
    calls.add('volume');
    expect(variables['exercises'], [
      {'exerciseId': 'Barbell_Squat', 'sets': 3},
    ]);
    return {
      'routineWeeklyVolume': {
        'muscles': [
          {'key': 'quads', 'sets': 3.0},
          {'key': 'glutes', 'sets': 2.1},
          {'key': 'hamstrings', 'sets': 0.9},
        ],
        'unweightedSets': 0,
      },
    };
  }

  @override
  void close() {}
}

void main() {
  testWidgets(
    'calcula cargas y volumen para un ejercicio elegido en una rutina nueva',
    (t) async {
      t.view.physicalSize = const Size(412, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final server = _Server();
      final app = MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('es'),
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routes: {
          CoachExerciseLibraryPage.routeName: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.pop(context, [
                const ExerciseCatalogItem(
                  id: 'item',
                  exerciseId: 'Barbell_Squat',
                  name: LocalizedValue(en: 'Squat', es: 'Sentadilla'),
                  primaryMuscles: [],
                  secondaryMuscles: [],
                  instructions: LocalizedStringList(en: [], es: []),
                  images: [],
                ),
              ]),
              child: const Text('Sentadilla'),
            ),
          ),
        },
        home: CoachCreateRoutinePage(
          getExercisesUseCase: GetExercisesUseCase(_Exercises()),
          routineCalculations: RoutineCalculations(server, () => 'test'),
        ),
      );
      await t.pumpWidget(app);
      await t.pumpAndSettle();
      expect(server.calls, isEmpty);
      expect(find.text('Plantillas de mesociclo'), findsNothing);
      Future<void> tapText(String label) async {
        final target = find.text(label).first;
        await t.ensureVisible(target);
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tapText('Seleccionar ejercicios');
      await tapText('Sentadilla');
      await t.drag(find.byType(CustomScrollView).first, const Offset(0, -500));
      await t.pumpAndSettle();
      await tapText('Configurar series');
      await tapText('Calcular cargas');
      final dialog = find.byType(AlertDialog);
      final inputs = find.descendant(
        of: dialog,
        matching: find.byType(TextField),
      );
      for (final (i, value) in ['100', '82,5', '-2,5'].indexed) {
        await t.enterText(inputs.at(i), value);
      }
      await tapText('Calcular');
      expect(find.text('82,5'), findsOneWidget);
      await tapText('Aplicar series');
      expect(find.text('Editar 3 series'), findsOneWidget);
      await t.drag(find.byType(CustomScrollView).first, const Offset(0, 900));
      await t.pumpAndSettle();
      await tapText('Volumen semanal');
      expect(find.text('Cuádriceps'), findsOneWidget);
      expect(server.calls, ['load', 'volume']);
    },
  );
}
