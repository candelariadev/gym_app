import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/connectivity/internet_availability_controller.dart';
import 'package:gym_app/features/coach/presentation/pages/coach_exercise_library_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';

void main() {
  testWidgets('avisa sin internet y recupera el catálogo al reconectar', (tester) async {
    final online = ValueNotifier<bool?>(null);
    addTearDown(online.dispose);
    final repository = _CatalogRepository()..unavailable = true;
    await tester.pumpWidget(InternetAvailabilityScope(
      availability: online,
      child: _host(const Locale('es'), repository),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión a internet'), findsNothing);
    online.value = false;
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión a internet'), findsOneWidget);
    repository.unavailable = false;
    online.value = true;
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión a internet'), findsNothing);
    expect(find.text('Press de banca'), findsOneWidget);
    online.value = false;
    await tester.pumpAndSettle();
    expect(find.text('Press de banca'), findsOneWidget);
    expect(find.text('Sin conexión a internet'), findsOneWidget);
  });

  testWidgets('muestra nombre y taxonomia en español', (tester) async {
    final repository = _CatalogRepository();
    await tester.pumpWidget(_host(const Locale('es'), repository));
    await tester.pumpAndSettle();

    expect(find.text('Catálogo de ejercicios'), findsOneWidget);
    expect(find.text('Press de banca'), findsOneWidget);
    expect(find.text('Intermedio'), findsOneWidget);
    expect(find.text('Pecho'), findsOneWidget);
  });

  testWidgets('busca en servidor y presenta el catálogo en inglés', (
    tester,
  ) async {
    final repository = _CatalogRepository();
    await tester.pumpWidget(_host(const Locale('en'), repository));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('Intermediate'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'press');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(repository.lastRequest?.search, 'press');
    expect(repository.lastRequest?.page, 0);
  });

  testWidgets('permite seleccionar varios ejercicios y devolverlos juntos', (
    tester,
  ) async {
    final repository = _CatalogRepository();
    List<ExerciseCatalogItem>? selected;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                selected = await Navigator.of(context).push(
                  MaterialPageRoute<List<ExerciseCatalogItem>>(
                    builder: (_) => CoachExerciseLibraryPage(
                      getExercisesUseCase: GetExercisesUseCase(repository),
                      selectionMode: true,
                    ),
                  ),
                );
              },
              child: const Text('Abrir catálogo'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir catálogo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exercise-selection-bench-press')));
    await tester.tap(find.byKey(const Key('exercise-selection-squat')));
    await tester.pump();

    expect(find.text('2 seleccionados'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-exercise-selection')));
    await tester.pumpAndSettle();

    expect(selected?.map((item) => item.exerciseId), ['bench-press', 'squat']);
  });

  testWidgets('cerrar el detalle conserva la selección del catálogo', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const Locale('es'), _CatalogRepository()));
    await tester.pumpAndSettle();

    Future<void> cerrarDetalle(String nombre) async {
      await tester.tap(find.text(nombre));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Catálogo de ejercicios'), findsOneWidget);
    }

    await cerrarDetalle('Press de banca');
    expect(find.text('Ningún ejercicio seleccionado'), findsOneWidget);

    await tester.tap(find.byKey(const Key('exercise-selection-squat')));
    await tester.pump();
    await cerrarDetalle('Sentadilla');
    expect(find.text('1 seleccionado'), findsOneWidget);
  });

  testWidgets('cierra el detalle antes de abrir el editor de video', (
    tester,
  ) async {
    final repository = _CatalogRepository();
    await tester.pumpWidget(
      _host(const Locale('es'), repository, canManageVideos: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Press de banca').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asignar video de YouTube'));
    await tester.pumpAndSettle();

    expect(find.text('Video de ejecución'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField),
      'https://youtu.be/abcdefghijk',
    );
    await tester.tap(find.text('Guardar video'));
    await tester.pumpAndSettle();

    expect(repository.updatedExerciseId, 'bench-press');
    expect(repository.updatedYoutubeUrl, 'https://youtu.be/abcdefghijk');
    expect(tester.takeException(), isNull);
  });
}

Widget _host(
  Locale locale,
  ExerciseCatalogRepository repository, {
  bool canManageVideos = false,
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.light(),
    home: CoachExerciseLibraryPage(
      getExercisesUseCase: GetExercisesUseCase(repository),
      updateExerciseVideoUseCase: canManageVideos
          ? UpdateExerciseVideoUseCase(repository)
          : null,
      selectionMode: !canManageVideos,
    ),
  );
}

class _CatalogRepository implements ExerciseCatalogRepository {
  bool unavailable = false;
  ExerciseCatalogRequest? lastRequest;
  String? updatedExerciseId;
  String? updatedYoutubeUrl;

  @override
  Future<ExerciseCatalogPage> getPage(ExerciseCatalogRequest request) async {
    lastRequest = request;
    if (unavailable) throw const ExerciseCatalogException(ExerciseCatalogErrorCode.network);
    return ExerciseCatalogPage(
      items: const [
        ExerciseCatalogItem(
          id: '1',
          exerciseId: 'bench-press',
          name: LocalizedValue(en: 'Bench Press', es: 'Press de banca'),
          level: 'intermediate',
          equipment: 'barbell',
          category: 'strength',
          primaryMuscles: ['chest'],
          secondaryMuscles: ['triceps'],
          instructions: LocalizedStringList(
            en: ['Press the bar.'],
            es: ['Empuja la barra.'],
          ),
          images: [],
        ),
        ExerciseCatalogItem(
          id: '2',
          exerciseId: 'squat',
          name: LocalizedValue(en: 'Squat', es: 'Sentadilla'),
          level: 'beginner',
          equipment: 'barbell',
          category: 'strength',
          primaryMuscles: ['quadriceps'],
          secondaryMuscles: ['glutes'],
          instructions: LocalizedStringList(
            en: ['Bend your knees.'],
            es: ['Flexiona las rodillas.'],
          ),
          images: [],
        ),
      ],
      page: request.page,
      size: request.size,
      total: 2,
      totalPages: 1,
    );
  }

  @override
  Future<ExerciseCatalogItem> updateVideo({
    required String exerciseId,
    required String? youtubeUrl,
  }) async {
    updatedExerciseId = exerciseId;
    updatedYoutubeUrl = youtubeUrl;
    return ExerciseCatalogItem(
      id: '1',
      exerciseId: exerciseId,
      name: const LocalizedValue(en: 'Bench Press', es: 'Press de banca'),
      level: 'intermediate',
      equipment: 'barbell',
      category: 'strength',
      primaryMuscles: const ['chest'],
      secondaryMuscles: const ['triceps'],
      instructions: const LocalizedStringList(
        en: ['Press the bar.'],
        es: ['Empuja la barra.'],
      ),
      images: const [],
      youtubeUrl: youtubeUrl,
    );
  }
}
