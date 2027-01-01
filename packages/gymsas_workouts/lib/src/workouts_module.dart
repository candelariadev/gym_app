import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_offline/gymsas_offline.dart';
import 'infrastructure/offline/offline_workout_repository.dart';
import 'domain/ports/workout_repository.dart';
import 'domain/entities/training_method.dart';
import 'infrastructure/repositories/training_method_catalog.dart';
import 'infrastructure/repositories/routine_calculations.dart';
import 'infrastructure/repositories/training_tour.dart';
import 'infrastructure/repositories/body_measurements.dart';
import 'domain/ports/workout_wallpaper_access.dart';
import 'infrastructure/repositories/workout_wallpaper_repository.dart';
import 'application/get_workout_progress.dart';
import 'application/get_confirmed_workout_use_case.dart';
import 'application/record_workout_performance.dart';
import 'infrastructure/repositories/workout_progress_repository.dart';

import 'application/assign_workout_use_case.dart';
import 'application/get_my_workout_sessions_use_case.dart';
import 'application/get_my_workouts_use_case.dart';
import 'application/finish_workout_session_use_case.dart';
import 'application/pause_workout_session_use_case.dart';
import 'application/start_workout_session_use_case.dart';
import 'infrastructure/datasources/workout_graphql_data_source.dart';
import 'infrastructure/mappers/workout_error_mapper.dart';
import 'infrastructure/repositories/workout_repository_impl.dart';

class WorkoutsModule {
  WorkoutsModule._({
    required this.assignWorkout,
    required this.manageWorkouts,
    required this.loadTrainingMethods,
    required this.routineCalculations,
    required this.loadTrainingTour,
    required this.bodyMeasurements,
    required this.saveTrainingMethod,
    required this.trainingMethodsAccountChanged,
    required this.wallpaperAccess,
    required this.getMyWorkouts,
    required this.getMyWorkoutSessions,
    required this.startWorkoutSession,
    required this.pauseWorkoutSession,
    required this.finishWorkoutSession,
    required this.getWorkoutProgress,
    required this.recordWorkoutPerformance,
    required this.getConfirmedWorkout,
    required GraphQlClient client,
    this.offlineRepository,
  }) : _client = client;

  factory WorkoutsModule.production({
    required String graphQlEndpoint,
    required String? Function() accessTokenProvider,
    ApiTrace trace = const DeveloperApiTrace(),
    OfflineDocumentStore? localStore,
    OfflineIdentity? Function()? identityProvider,
    OfflineIdentity? Function()? catalogIdentityProvider,
    bool Function()? canSynchronize,
    GraphQlClient? graphQlClient,
  }) {
    final client =
        graphQlClient ??
        HttpGraphQlClient(endpoint: graphQlEndpoint, trace: trace);
    final progress = GraphQlWorkoutProgressRepository(
      client,
      accessTokenProvider,
    );
    final repository = WorkoutRepositoryImpl(
      dataSource: WorkoutGraphQlDataSource(client),
      accessTokenProvider: accessTokenProvider,
      errorMapper: const WorkoutErrorMapper(),
      trace: trace,
    );
    final offline = localStore == null || identityProvider == null
        ? null
        : OfflineWorkoutRepository(
            remote: repository,
            performance: progress,
            checkpoint: progress,
            progress: progress,
            store: localStore,
            identity: identityProvider,
            canSynchronize:
                canSynchronize ?? () => accessTokenProvider() != null,
          );
    final WorkoutRepository reads = offline ?? repository;
    final catalog = GraphQlTrainingMethodCatalog(
      client,
      accessTokenProvider,
      accountScope: () =>
          (catalogIdentityProvider ?? identityProvider)?.call()?.scope,
      store: localStore,
    );
    return WorkoutsModule._(
      loadTrainingMethods: catalog.load,
      bodyMeasurements: GraphQlBodyMeasurements(client, accessTokenProvider),
      loadTrainingTour: TrainingTourCatalog(client, accessTokenProvider).load,
      routineCalculations: RoutineCalculations(client, accessTokenProvider),
      saveTrainingMethod: catalog.save,
      trainingMethodsAccountChanged: catalog.accountChanged,
      assignWorkout: AssignWorkoutUseCase(repository),
      manageWorkouts: offline ?? repository,
      wallpaperAccess: GraphQlWorkoutWallpaperAccess(
        client,
        accessTokenProvider,
        identity: identityProvider,
        offline: offline,
      ),
      getConfirmedWorkout: GetConfirmedWorkoutUseCase(
        repository,
        cache: offline,
      ),
      getMyWorkouts: GetMyWorkoutsUseCase(reads),
      getMyWorkoutSessions: GetMyWorkoutSessionsUseCase(reads),
      startWorkoutSession: StartWorkoutSessionUseCase(reads),
      pauseWorkoutSession: PauseWorkoutSessionUseCase(reads),
      finishWorkoutSession: FinishWorkoutSessionUseCase(reads),
      getWorkoutProgress: GetWorkoutProgress(
        offline ?? progress,
        invalidations: offline?.progressInvalidations ?? const Stream.empty(),
      ),
      recordWorkoutPerformance: RecordWorkoutPerformance(offline ?? progress),
      offlineRepository: offline,
      client: client,
    );
  }

  final AssignWorkoutUseCase assignWorkout;
  final WorkoutManagementPort manageWorkouts;
  final LoadTrainingMethods loadTrainingMethods;
  final RoutineCalculations routineCalculations;
  final LoadTrainingTour loadTrainingTour;
  final BodyMeasurements bodyMeasurements;
  final SaveTrainingMethod saveTrainingMethod;
  final void Function() trainingMethodsAccountChanged;
  final WorkoutWallpaperAccess wallpaperAccess;
  final GetConfirmedWorkoutUseCase getConfirmedWorkout;
  final GetMyWorkoutsUseCase getMyWorkouts;
  final GetMyWorkoutSessionsUseCase getMyWorkoutSessions;
  final StartWorkoutSessionUseCase startWorkoutSession;
  final PauseWorkoutSessionUseCase pauseWorkoutSession;
  final FinishWorkoutSessionUseCase finishWorkoutSession;
  final GetWorkoutProgress getWorkoutProgress;
  final RecordWorkoutPerformance recordWorkoutPerformance;
  final GraphQlClient _client;
  final OfflineWorkoutRepository? offlineRepository;

  void dispose() {
    offlineRepository?.dispose();
    _client.close();
  }
}
