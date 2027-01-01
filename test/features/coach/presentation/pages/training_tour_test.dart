import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/coach/presentation/pages/coach_create_routine_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

class _Exercises extends Fake implements ExerciseCatalogRepository {}

void main() {
  testWidgets(
    'el tour carga al abrirse, usa datos del borrador y regresa sin modificarlo',
    (tester) async {
      var calls = 0;
      Future<List<TrainingTourStep>> load(
        TrainingTourScreen screen,
        String lang,
      ) async {
        expect(screen, TrainingTourScreen.editor);
        expect(lang, 'es');
        if (++calls == 1) throw Exception('offline');
        return [
          (
            anchor: 'exercise',
            title: 'Pauta publicada',
            body: 'Lee las repeticiones.',
          ),
          (
            anchor: 'notes',
            title: 'Indicación técnica',
            body: 'Revisa la nota.',
          ),
          (
            anchor: 'future-anchor',
            title: 'Paso nuevo',
            body: 'Texto actualizado.',
          ),
        ];
      }

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CoachCreateRoutinePage(
            getExercisesUseCase: GetExercisesUseCase(_Exercises()),
            loadTrainingTour: load,
            editing: const Workout(
              routineId: 'routine',
              userId: 'client',
              name: 'Bloque propio',
              status: 'ACTIVE',
              days: [
                WorkoutDayPlan(
                  day: WorkoutDay.monday,
                  exercises: [
                    WorkoutExercise(
                      exerciseId: 'squat',
                      name: 'Sentadilla',
                      sets: 3,
                      reps: 8,
                      restSeconds: 90,
                      notes: 'Pausa breve',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(calls, 0);
      await tester.tap(find.text('Guía de la rutina'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Volver a intentar'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Sentadilla · 3 series · 8 reps'),
        findsOneWidget,
      );
      await tester.tap(find.text('Siguiente'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pausa breve'), findsOneWidget);
      await tester.tap(find.text('Anterior'));
      await tester.pumpAndSettle();
      expect(find.text('Pauta publicada'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Siguiente'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Paso nuevo'), findsOneWidget);
      await tester.tap(find.text('Volver a la rutina'));
      await tester.pumpAndSettle();
      expect(find.text('Bloque propio'), findsOneWidget);
      expect(calls, 2);
    },
  );
}
