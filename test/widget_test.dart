import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app/app_dependencies.dart';
import 'package:gym_app/app/gym_app.dart';
import 'package:gym_app/app/navigation/gym_router.dart';
import 'package:gym_app/core/config/app_config.dart';
import 'package:gym_app/features/auth/presentation/controllers/session_controller.dart';
import 'package:gym_app/features/auth/presentation/pages/login_page.dart';
import 'package:gym_app/features/workout/application/my_workouts_controller.dart';
import 'package:gym_app/features/workout/application/workout_exercise_metadata_resolver.dart';
import 'package:gym_app/features/workout/application/workout_session_store.dart';
import 'package:gym_app/features/membership/application/gym_membership_controller.dart';
import 'package:gym_app/features/notifications/application/notifications_controller.dart';
import 'package:gym_app/features/workout/infrastructure/workout_demo_data.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_clients/gymsas_clients.dart'
    hide WorkoutDay, WorkoutDayPlan, WorkoutExercise;
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_dashboard/gymsas_dashboard.dart';
import 'package:gymsas_membership/gymsas_membership.dart';
import 'package:gymsas_notifications/gymsas_notifications.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../packages/gymsas_notifications/test/support.dart' as notifications;
import 'features/notifications/notifications_controller_test.dart'
    show FakePush;

void main() {
  testWidgets('valida usuario y contrasena vacios', (tester) async {
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(UserRole.advised),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump();

    expect(find.text('Ingresa tu usuario'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña'), findsOneWidget);
  });

  testWidgets('muestra la experiencia firmada del entrenador', (tester) async {
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(UserRole.trainer),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'coach_demo');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('ENTRENADOR'), findsOneWidget);
    expect(find.text('Mis asesorados'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Pendientes'), findsNothing);
    expect(find.text('Entrenamiento de hoy'), findsNothing);
  });

  testWidgets('abre el flujo modular de rutinas del entrenador', (
    tester,
  ) async {
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(UserRole.trainer),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'coach_demo');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Crear rutina'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crear rutina'));
    await tester.pumpAndSettle();

    expect(find.text('Guardar rutina'), findsOneWidget);
    expect(find.text('Nombre de la rutina'), findsOneWidget);
  });

  testWidgets('muestra la experiencia firmada del asesorado', (tester) async {
    final sessions = [
      WorkoutSession(
        id: 'latest-legacy',
        routineId: 'routine-1',
        userId: 'advised_demo',
        status: 'COMPLETED',
        completedAt: DateTime(2026, 11, 28),
      ),
      WorkoutSession(
        id: 'partial',
        routineId: 'routine-1',
        userId: 'advised_demo',
        status: 'COMPLETED',
        completedAt: DateTime(2026, 11, 27),
        exercises: const [
          WorkoutSessionExercise(
            exerciseId: 'squat',
            plannedSets: 4,
            sets: [
              WorkoutSet(setNumber: 1, reps: 10, completed: true),
              WorkoutSet(setNumber: 2, reps: 10, completed: true),
            ],
          ),
        ],
      ),
      WorkoutSession(
        id: 'active',
        routineId: 'routine-1',
        userId: 'advised_demo',
        status: 'IN_PROGRESS',
        startedAt: DateTime(2026, 11, 28),
        exercises: const [
          WorkoutSessionExercise(
            exerciseId: 'squat',
            plannedSets: 1,
            sets: [WorkoutSet(setNumber: 1, reps: 10, completed: true)],
          ),
        ],
      ),
    ];
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(
          UserRole.advised,
          workoutSessions: sessions,
        ),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'advised_demo');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('ASESORADO'), findsOneWidget);
    expect(find.text('Series completadas'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^50\s*%$')), findsOneWidget);
    expect(find.text('Entrenamiento de hoy'), findsOneWidget);
    expect(find.text('Mis asesorados'), findsNothing);
    expect(find.text('Crear mi rutina'), findsNothing);
    expect(find.text('Planes'), findsNothing);
    expect(find.text('Mi gimnasio'), findsOneWidget);

    await tester.tap(find.text('Mi gimnasio'));
    await tester.pumpAndSettle();

    expect(find.text('Acerca de mi gimnasio'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('my-gym-list')),
      const Offset(0, -360),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('2026'), findsOneWidget);
  });

  testWidgets('muestra la mensualidad en Inicio sin diálogo al desbloquear', (
    tester,
  ) async {
    final today = DateTime.now();
    final expiration = DateTime(
      today.year,
      today.month,
      today.day,
    ).add(const Duration(days: 5));
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(
          UserRole.advised,
          membershipExpiresOn: expiration,
        ),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'advised_demo');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Tu mensualidad está por vencer'), findsOneWidget);
    expect(find.textContaining('vence en 5 días'), findsOneWidget);

    expect(find.byType(AlertDialog), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Tu mensualidad está por vencer'), findsOneWidget);

    final notice = find.text('Tu mensualidad está por vencer');
    await tester.ensureVisible(notice);
    await tester.tap(notice);
    await tester.pumpAndSettle();

    expect(find.text('Acerca de mi gimnasio'), findsOneWidget);
    expect(find.text('Tu mensualidad está por vencer'), findsNothing);
  });

  testWidgets('OAuth existente redirige segun el rol devuelto por el BFF', (
    tester,
  ) async {
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(
          UserRole.trainer,
          federatedRole: UserRole.advised,
        ),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continuar con Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar con Google'));
    await tester.pumpAndSettle();

    expect(find.text('ASESORADO'), findsOneWidget);
    expect(find.text('Entrenamiento de hoy'), findsOneWidget);
    expect(find.text('ENTRENADOR'), findsNothing);
    expect(find.text('Crear mi rutina'), findsOneWidget);
    expect(find.text('Planes'), findsOneWidget);
    expect(find.text('Mi gimnasio'), findsNothing);

    await tester.ensureVisible(find.text('Crear mi rutina'));
    await tester.tap(find.text('Crear mi rutina'));
    await tester.pumpAndSettle();

    expect(find.text('Nombre de la rutina'), findsOneWidget);
    expect(find.text('Guardar rutina'), findsOneWidget);
  });

  testWidgets(
    'Google muestra editar y eliminar directamente en la rutina propia',
    (tester) async {
      const routines = [
        Workout(
          routineId: 'own-routine',
          userId: 'oauth-user',
          callerId: 'oauth-user',
          name: 'Rutina propia',
          status: 'ACTIVE',
          version: 2,
        ),
        Workout(
          routineId: 'coach-routine',
          userId: 'oauth-user',
          callerId: 'coach-demo',
          name: 'Rutina del entrenador',
          status: 'ACTIVE',
          version: 1,
        ),
      ];
      await tester.pumpWidget(
        GymApp(
          dependencies: _dependencies(
            UserRole.advised,
            federatedRole: UserRole.advised,
            workouts: routines,
            manageWorkouts: _FakeWorkoutManagement(),
          ),
          locale: const Locale('es'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continuar con Google'));
      await tester.tap(find.text('Continuar con Google'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Entrenamiento de hoy'));
      await tester.tap(find.text('Entrenamiento de hoy'));
      await tester.pumpAndSettle();

      final ownCard = find.byKey(const ValueKey('own-routine'));
      final coachCard = find.byKey(const ValueKey('coach-routine'));
      final editAction = find.byTooltip('Editar rutina');
      final deleteAction = find.byTooltip('Eliminar rutina');
      expect(
        find.descendant(of: ownCard, matching: editAction),
        findsOneWidget,
      );
      expect(
        find.descendant(of: ownCard, matching: deleteAction),
        findsOneWidget,
      );
      expect(
        find.descendant(of: coachCard, matching: editAction),
        findsNothing,
      );
      expect(
        find.descendant(of: coachCard, matching: deleteAction),
        findsNothing,
      );

      await tester.ensureVisible(editAction);
      await tester.tap(editAction);
      await tester.pumpAndSettle();
      expect(find.text('Rutina propia'), findsOneWidget);
      expect(find.text('Guardar rutina'), findsOneWidget);
    },
  );

  testWidgets('OAuth individual entrenador crea una rutina para si mismo', (
    tester,
  ) async {
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(
          UserRole.advised,
          federatedRole: UserRole.trainer,
        ),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continuar con Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar con Google'));
    await tester.pumpAndSettle();
    expect(find.text('Planes'), findsNothing);
    await tester.ensureVisible(find.text('Crear rutina'));
    await tester.tap(find.text('Crear rutina'));
    await tester.pumpAndSettle();

    expect(find.text('Crear mi rutina'), findsOneWidget);
    expect(find.text('Guardar rutina'), findsOneWidget);
  });

  testWidgets(
    'tocar una rutina abre su detalle y el inicio requiere el botón',
    (tester) async {
      final started = <StartWorkoutSessionCommand>[];
      const exercise = WorkoutExercise(
        exerciseId: 'squat',
        name: 'Sentadilla',
        sets: 3,
        reps: 10,
        restSeconds: 60,
      );
      final repository = _FakeWorkoutRepository(
        workouts: const [
          Workout(
            routineId: 'gym-routine',
            userId: 'advised_demo',
            callerId: 'coach-demo',
            name: 'Rutina semanal',
            status: 'ACTIVE',
            days: [
              WorkoutDayPlan(day: WorkoutDay.monday, exercises: [exercise]),
              WorkoutDayPlan(day: WorkoutDay.thursday, exercises: [exercise]),
            ],
          ),
        ],
        onStart: (command) {
          started.add(command);
          return WorkoutSession(
            id: 'session-1',
            routineId: command.routineId,
            userId: 'advised_demo',
            status: 'IN_PROGRESS',
            scheduledDay: command.scheduledDay,
          );
        },
      );
      await tester.pumpWidget(
        GymApp(
          dependencies: _dependencies(
            UserRole.advised,
            workoutRepository: repository,
          ),
          locale: const Locale('es'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'advised_demo');
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Entrenamiento de hoy'));
      await tester.tap(find.text('Entrenamiento de hoy'));
      await tester.pumpAndSettle();

      expect(find.text('Iniciar entrenamiento'), findsOneWidget);
      await tester.tap(find.text('Rutina semanal'));
      await tester.pumpAndSettle();
      expect(find.text('Detalle de rutina'), findsOneWidget);
      expect(started, isEmpty);

      final start = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Iniciar entrenamiento'),
      );
      await tester.tap(start);
      await tester.pumpAndSettle();
      expect(find.text('Elige el día que vas a entrenar.'), findsOneWidget);
      expect(started, isEmpty);

      final day = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Jueves'),
      );
      await tester.tap(day);
      await tester.pumpAndSettle();
      expect(started.single.routineId, 'gym-routine');
      expect(started.single.scheduledDay, 'THURSDAY');
    },
  );

  testWidgets('el calendario abre el resumen de un entrenamiento terminado', (
    tester,
  ) async {
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, 1);
    final access = _FakeWallpaperAccess();
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(
          UserRole.advised,
          workoutWallpaperAccess: access,
          workoutSessions: [
            WorkoutSession(
              id: 'old-completed',
              routineId: 'deleted-routine',
              userId: 'advised_demo',
              status: 'COMPLETED',
              completedAt: date,
              totalDurationSeconds: 2400,
              exercises: const [
                WorkoutSessionExercise(
                  exerciseId: 'sentadilla',
                  sets: [
                    WorkoutSet(
                      setNumber: 1,
                      reps: 10,
                      weightKg: 40,
                      completed: true,
                    ),
                  ],
                ),
              ],
            ),
            WorkoutSession(
              id: 'yet-unfinished',
              routineId: 'another-routine',
              userId: 'advised_demo',
              status: 'PAUSED',
              startedAt: date,
            ),
          ],
        ),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'advised_demo');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendario'));
    await tester.pumpAndSettle();

    final generate = find.byTooltip('Generar imagen del entrenamiento');
    await tester.scrollUntilVisible(
      generate,
      240,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('workout-history-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(generate, findsOneWidget);
    await tester.tap(generate);
    await tester.pumpAndSettle();
    expect(find.text('Resumen del entrenamiento'), findsOneWidget);
    expect(find.text('40 min'), findsOneWidget);
    expect(find.text('400 kg'), findsOneWidget);
    expect(find.text('Compartir'), findsOneWidget);
    expect(access.lookups, ['old-completed']);
  });

  testWidgets('abre el listado modular de rutinas asignadas', (tester) async {
    final dependencies = _dependencies(UserRole.advised);
    await tester.pumpWidget(
      GymApp(dependencies: dependencies, locale: const Locale('es')),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'advised_demo');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Entrenamiento de hoy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entrenamiento de hoy'));
    await tester.pumpAndSettle();

    expect(find.text('Rutinas asignadas'), findsOneWidget);
    expect(find.text('Aún no tienes rutinas asignadas.'), findsOneWidget);

    final current = dependencies.sessionController.session!;
    dependencies.sessionController.authenticated(
      AuthSession(
        accessToken: 'renewed-access',
        accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
        refreshToken: 'renewed-refresh',
        refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
        ownerId: current.ownerId,
        user: current.user,
        role: current.role,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rutinas asignadas'), findsOneWidget);
  });

  testWidgets('un aviso se muestra solo en el sistema y conserva la ruta', (
    tester,
  ) async {
    final harness = notifications.Harness()
      ..account = notifications.session(trainer: false);
    final push = FakePush();
    final controller = NotificationsController(
      repository: harness.repo,
      account: () => harness.account,
      push: push,
    );
    addTearDown(harness.repo.dispose);
    addTearDown(push.close);
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(
          UserRole.advised,
          notificationsController: controller,
        ),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'advised_demo');
    await tester.enterText(find.byType(TextFormField).at(1), '123456');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Entrenamiento de hoy'));
    await tester.tap(find.text('Entrenamiento de hoy'));
    await tester.pumpAndSettle();
    await controller.enablePush();
    await tester.pumpAndSettle();

    final screen = find.text('Rutinas asignadas');
    final routerFinder = find.byWidgetPredicate((widget) => widget is Router);
    final router = tester.element(routerFinder);
    final route = ModalRoute.of(tester.element(screen));
    push.messages.add(
      const PushForegroundMessage(
        notificationId: 'notice-1',
        type: 'tenant_announcement',
        title: 'Aviso del gimnasio',
        body: 'Hoy cerramos temprano.',
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(push.presented, ['notice-1']);
    expect(find.text('Hoy cerramos temprano.'), findsNothing);
    expect(find.text('Aviso del gimnasio'), findsNothing);
    expect(tester.element(routerFinder), same(router));
    expect(ModalRoute.of(tester.element(screen)), same(route));
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Entrenamiento de hoy'), findsOneWidget);
    final bell = find.byTooltip('Notificaciones');
    expect(
      find.descendant(of: find.byType(AppBar), matching: bell),
      findsOneWidget,
    );
    await tester.tap(bell);
    await tester.pumpAndSettle();
    expect(find.text('Todavía no tienes notificaciones.'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(bell, findsNothing);
    expect(find.text('Notificaciones push'), findsOneWidget);

    expect(tester.element(routerFinder), same(router));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('presenta la interfaz en ingles', (tester) async {
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(UserRole.advised),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('una ruta profunda no omite el guard de sesion', (tester) async {
    await tester.pumpWidget(
      GymApp(
        dependencies: _dependencies(UserRole.advised),
        locale: const Locale('es'),
      ),
    );
    await tester.pumpAndSettle();

    final router = Router.of(tester.element(find.byType(LoginPage)));
    final delegate = router.routerDelegate as GymRouterDelegate;
    await delegate.setNewRoutePath(GymRoutePath.trainer);
    await tester.pump();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('ENTRENADOR'), findsNothing);
  });

  testWidgets('GymApp libera las dependencias que posee', (tester) async {
    var moduleDisposed = false;
    final dependencies = _dependencies(
      UserRole.advised,
      onDispose: () => moduleDisposed = true,
    );
    await tester.pumpWidget(
      GymApp(dependencies: dependencies, locale: const Locale('es')),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());

    expect(dependencies.isDisposed, isTrue);
    expect(moduleDisposed, isTrue);
  });
}

AppDependencies _dependencies(
  UserRole role, {
  UserRole? federatedRole,
  DateTime? membershipExpiresOn,
  List<WorkoutSession> workoutSessions = const [],
  List<Workout> workouts = const [],
  WorkoutRepository? workoutRepository,
  WorkoutWallpaperAccess? workoutWallpaperAccess,
  WorkoutManagementPort? manageWorkouts,
  NotificationsController? notificationsController,
  void Function()? onDispose,
}) {
  final sessions = _MemorySessionRepository();
  final authRepository = _FakeAuthRepository(role);
  final identityProvider = _FakeExternalIdentityProvider();
  final exerciseRepository = _FakeExerciseCatalogRepository();
  final federatedRepository = federatedRole == null
      ? null
      : _FakeFederatedAuthRepository(federatedRole);
  return AppDependencies(
    manageWorkouts: manageWorkouts,
    workoutWallpaperAccess: workoutWallpaperAccess,
    notificationsController: notificationsController,
    config: const AppConfig(graphQlUrl: 'http://localhost/graphql'),
    loginUseCase: LoginUseCase(
      authRepository: authRepository,
      sessionRepository: sessions,
    ),
    sessionController: SessionController(
      sessionRepository: sessions,
      logoutUseCase: LogoutUseCase(sessions),
      refreshSessionUseCase: RefreshSessionUseCase(
        authRepository: authRepository,
        sessionRepository: sessions,
      ),
    ),
    workoutSessionStore: WorkoutSessionStore(
      initialSession: WorkoutDemoData.session,
    ),
    getTrainerClientsUseCase: GetTrainerClientsUseCase(
      _FakeTrainerClientRepository(),
    ),
    getMyTrainersUseCase: GetMyTrainersUseCase(_FakeAdvisedTrainerRepository()),
    getTrainerDashboardUseCase: GetTrainerDashboardUseCase(
      _FakeTrainerDashboardRepository(),
    ),
    getExercisesUseCase: GetExercisesUseCase(exerciseRepository),
    updateExerciseVideoUseCase: UpdateExerciseVideoUseCase(exerciseRepository),
    assignWorkoutUseCase: AssignWorkoutUseCase(_FakeWorkoutRepository()),
    myWorkoutsController: MyWorkoutsController(
      getMyWorkouts: GetMyWorkoutsUseCase(
        workoutRepository ?? _FakeWorkoutRepository(workouts: workouts),
      ),
      getMyWorkoutSessions: GetMyWorkoutSessionsUseCase(
        _FakeWorkoutRepository(sessions: workoutSessions),
      ),
      startWorkoutSession: StartWorkoutSessionUseCase(
        workoutRepository ?? _FakeWorkoutRepository(),
      ),
      pauseWorkoutSession: PauseWorkoutSessionUseCase(_FakeWorkoutRepository()),
      finishWorkoutSession: FinishWorkoutSessionUseCase(
        _FakeWorkoutRepository(),
      ),
      exerciseMetadataResolver: WorkoutExerciseMetadataResolver(
        getExercisesUseCase: GetExercisesUseCase(
          _FakeExerciseCatalogRepository(),
        ),
      ),
    ),
    gymMembershipController: GymMembershipController(
      GetMyGymMembershipUseCase(
        _FakeGymMembershipRepository(
          membershipExpiresOn ?? DateTime(2026, 12, 15),
        ),
      ),
    ),
    signInWithGoogleUseCase: federatedRepository == null
        ? null
        : SignInWithGoogleUseCase(
            identityProvider,
            federatedRepository,
            sessions,
          ),
    completeIndividualOnboardingUseCase: federatedRepository == null
        ? null
        : CompleteIndividualOnboardingUseCase(
            identityProvider,
            federatedRepository,
            sessions,
          ),
    onDispose: onDispose,
  );
}

class _FakeExternalIdentityProvider implements ExternalIdentityProvider {
  @override
  Future<String> signInWithGoogle() async => 'firebase-id-token';

  @override
  Future<String> refreshIdToken() async => 'refreshed-firebase-id-token';

  @override
  Future<void> signOut() async {}
}

class _FakeFederatedAuthRepository implements FederatedAuthRepository {
  const _FakeFederatedAuthRepository(this.role);

  final UserRole role;

  @override
  Future<FederatedAuthFlow> signIn(String idToken) async => _flow();

  @override
  Future<FederatedAuthFlow> completeOnboarding(
    IndividualOnboarding onboarding,
  ) async => _flow();

  FederatedAuthFlow _flow() {
    final session = AuthSession(
      accessToken: 'access',
      accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
      refreshToken: 'refresh',
      refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
      ownerId: 'individual-account',
      user: 'oauth-user',
      role: role,
      nickname: 'Kevin',
      firebaseUid: 'firebase-uid',
      authProvider: 'FIREBASE',
      accountType: 'INDIVIDUAL',
      plan: 'INDIVIDUAL',
    );
    return FederatedAuthFlow(
      state: FederatedAuthState.authenticated,
      identity: FederatedIdentity(
        uid: 'firebase-uid',
        email: 'user@example.com',
        name: 'Kevin',
        nickname: 'Kevin',
        role: role.backendValue,
        onboardingCompleted: true,
      ),
      session: session,
    );
  }
}

class _FakeTrainerDashboardRepository implements TrainerDashboardRepository {
  @override
  Future<TrainerDashboard> getDashboard() async => TrainerDashboard(
    activeClients: const DashboardMetric(
      value: 2,
      status: DashboardMetricStatus.available,
    ),
    assignedWorkouts: const DashboardMetric(
      value: 4,
      status: DashboardMetricStatus.available,
    ),
    generatedAt: DateTime.utc(2026, 8, 9),
  );
}

class _FakeGymMembershipRepository implements GymMembershipRepository {
  const _FakeGymMembershipRepository(this.expiresOn);

  final DateTime expiresOn;

  @override
  Future<GymMembership> getMine() async =>
      GymMembership(expiresOn: expiresOn, userStatus: 'ACTIVE');
}

class _FakeTrainerClientRepository implements TrainerClientRepository {
  @override
  Future<List<TrainerClient>> getClients() async => const [];
}

class _FakeAdvisedTrainerRepository implements AdvisedTrainerRepository {
  @override
  Future<List<AdvisedTrainer>> getTrainers() async => const [];
}

class _FakeExerciseCatalogRepository implements ExerciseCatalogRepository {
  @override
  Future<ExerciseCatalogPage> getPage(ExerciseCatalogRequest request) async {
    return ExerciseCatalogPage(
      items: const [],
      page: request.page,
      size: request.size,
      total: 0,
      totalPages: 0,
    );
  }

  @override
  Future<ExerciseCatalogItem> updateVideo({
    required String exerciseId,
    required String? youtubeUrl,
  }) {
    throw UnimplementedError();
  }
}

class _FakeWallpaperAccess implements WorkoutWallpaperAccess {
  final lookups = <String>[];

  @override
  Future<WorkoutWallpaperQuota> status(String sessionId) async {
    lookups.add(sessionId);
    return WorkoutWallpaperQuota(
      limit: 200,
      used: 0,
      remaining: 200,
      resetsAt: DateTime.now().add(const Duration(days: 1)),
      authorized: false,
    );
  }

  @override
  Future<WorkoutWallpaperQuota> authorize(String sessionId) =>
      throw UnimplementedError();
}

class _FakeWorkoutManagement implements WorkoutManagementPort {
  @override
  Future<Workout> updateWorkout(
    String routineId,
    int? version,
    AssignWorkoutCommand command,
  ) => throw UnimplementedError();

  @override
  Future<void> deleteWorkout(String routineId, int? version) =>
      throw UnimplementedError();
}

class _FakeWorkoutRepository implements WorkoutRepository {
  _FakeWorkoutRepository({
    this.sessions = const [],
    this.workouts = const [],
    this.onStart,
  });

  final WorkoutSession Function(StartWorkoutSessionCommand)? onStart;

  final List<Workout> workouts;

  final List<WorkoutSession> sessions;

  @override
  Future<Workout> assign(AssignWorkoutCommand command) async => Workout(
    routineId: 'routine-1',
    userId: command.userId,
    name: command.name,
    status: 'ACTIVE',
  );

  @override
  Future<List<Workout>> getMyWorkouts({bool? activeOnly}) async => workouts;

  @override
  Future<List<WorkoutSession>> getMyWorkoutSessions({bool? activeOnly}) async =>
      sessions;

  @override
  Future<WorkoutSession> startWorkoutSession(
    StartWorkoutSessionCommand command,
  ) async => onStart?.call(command) ?? (throw UnimplementedError());

  @override
  Future<WorkoutSession> pauseWorkoutSession(String sessionId) {
    throw UnimplementedError();
  }

  @override
  Future<WorkoutSession> finishWorkoutSession(String sessionId) {
    throw UnimplementedError();
  }
}

class _FakeAuthRepository implements AuthRepository {
  const _FakeAuthRepository(this.role);

  final UserRole role;

  @override
  Future<AuthSession> login(AuthCredentials credentials) async {
    return AuthSession(
      accessToken: 'access',
      accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
      refreshToken: 'refresh',
      refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
      ownerId: 'tenant_1',
      user: credentials.user,
      role: role,
    );
  }

  @override
  Future<AuthSession> refresh(String refreshToken) async {
    return AuthSession(
      accessToken: 'refreshed-access',
      accessTokenExpiresAt: DateTime.now().add(const Duration(hours: 1)),
      refreshToken: 'refreshed-refresh',
      refreshTokenExpiresAt: DateTime.now().add(const Duration(days: 1)),
      ownerId: 'tenant_1',
      user: 'test-user',
      role: role,
    );
  }
}

class _MemorySessionRepository implements SessionRepository {
  AuthSession? value;

  @override
  Future<void> clear() async => value = null;

  @override
  Future<AuthSession?> read() async => value;

  @override
  Future<void> save(AuthSession session) async => value = session;
}
