import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_clients/gymsas_clients.dart';
import 'package:gymsas_dashboard/gymsas_dashboard.dart';
import 'package:gymsas_membership/gymsas_membership.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_payments/gymsas_payments.dart';
import 'package:gymsas_products/gymsas_products.dart';
import 'package:gymsas_firebase_auth/gymsas_firebase_auth.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:gymsas_offline/gymsas_offline_flutter.dart';
import 'package:gymsas_notifications/gymsas_notifications.dart';
import 'package:gymsas_firebase_messaging/gymsas_firebase_messaging.dart';
import '../features/notifications/application/notifications_controller.dart';
import 'dart:async';
import 'dart:convert';
import '../core/offline/offline_sync_controller.dart';
import '../core/branding/tenant_branding_controller.dart';
import '../core/connectivity/internet_availability_controller.dart';

import '../core/config/app_config.dart';
import '../features/workout/application/my_workouts_controller.dart';
import '../features/workout/application/workout_exercise_metadata_resolver.dart';
import '../features/auth/presentation/controllers/session_controller.dart';
import '../features/workout/application/workout_session_store.dart';
import '../features/workout/infrastructure/platform_rest_alert.dart';
import '../features/payments/application/checkout_controller.dart';
import '../features/membership/application/gym_membership_controller.dart';
import '../features/products/application/product_availability_controller.dart';
import '../firebase_options.dart';

class AppDependencies {
  AppDependencies({
    required this.config,
    required this.loginUseCase,
    required this.sessionController,
    required this.workoutSessionStore,
    required this.myWorkoutsController,
    required this.getTrainerClientsUseCase,
    required this.getMyTrainersUseCase,
    required this.getTrainerDashboardUseCase,
    required this.getExercisesUseCase,
    required this.updateExerciseVideoUseCase,
    required this.assignWorkoutUseCase,
    this.getWorkoutProgress,
    this.manageWorkouts,
    this.loadTrainingMethods,
    this.routineCalculations,
    this.loadTrainingTour,
    this.bodyMeasurements,
    this.saveTrainingMethod,
    this.workoutWallpaperAccess,
    this.offlineSyncController,
    this.notificationsController,
    this.brandingController,
    this.gymMembershipController,
    this.gymProducts,
    this.productAvailabilityController,
    this.internetAvailabilityController,
    this.getConfirmedWorkout,
    this.signInWithGoogleUseCase,
    this.signInWithEmailUseCase,
    this.getFirebaseEmail,
    this.completeRequiredPasswordChange,
    this.changeMyPassword,
    this.requestAccountDeletion,
    this.completeIndividualOnboardingUseCase,
    this.appearanceStore,
    this.trace = const DeveloperApiTrace(),
    PaymentsModule? paymentsModule,
    void Function()? onDispose,
  }) : paymentsModule =
           paymentsModule ??
           PaymentsModule.mercadoPago(
             graphQlUrl: config.graphQlUrl,
             useMobileStore: config.useStoreBilling,
             publicKey: config.mercadoPagoPublicKey,
             accessTokenProvider: () => sessionController.session?.accessToken,
           ),
       _onDispose = onDispose;

  static Future<AppDependencies> production() async {
    final config = AppConfig.fromEnvironment();
    const trace = DeveloperApiTrace();
    final internetAvailabilityController =
        InternetAvailabilityController.production();
    final usesEmailOnIos =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    Future<FirebaseApp>? firebaseInitialization;
    Future<void> initializeFirebase() async {
      if (Firebase.apps.isNotEmpty) return;
      final pending = firebaseInitialization ??= Firebase.initializeApp(
        options: usesEmailOnIos ? null : DefaultFirebaseOptions.currentPlatform,
      );
      try {
        await pending;
      } finally {
        if (identical(firebaseInitialization, pending)) {
          firebaseInitialization = null;
        }
      }
    }

    HttpGraphQlClient? accountEmailClient;
    final FirebaseGoogleIdentityProvider? firebaseProvider;
    final FirebaseEmailIdentityProvider? emailProvider;
    if (usesEmailOnIos) {
      firebaseProvider = null;
      accountEmailClient = HttpGraphQlClient(
        endpoint: config.graphQlUrl,
        trace: trace,
      );
      emailProvider = FirebaseEmailIdentityProvider(
        emails: AccountEmailGraphQlDataSource(accountEmailClient),
        initialize: initializeFirebase,
      );
    } else {
      emailProvider = null;
      firebaseProvider = FirebaseGoogleIdentityProvider.deferred(
        initializeFirebase: initializeFirebase,
      );
    }
    late final NotificationsModule notificationsModule;
    final authModule = AuthModule.production(
      graphQlEndpoint: config.graphQlUrl,
      logoutInstallationId: () =>
          notificationsModule.repository.installationId(),
      externalIdentityProvider: firebaseProvider,
      emailIdentityProvider: emailProvider,
      trace: trace,
    );
    void retryPendingLogouts() {
      if (internetAvailabilityController.value == true) {
        unawaited(authModule.retryPendingLogouts());
      }
    }

    internetAvailabilityController.addListener(retryPendingLogouts);
    unawaited(authModule.retryPendingLogouts());
    NotificationsController? notificationsController;
    final sessionController = SessionController(
      sessionRepository: authModule.sessionRepository,
      logoutUseCase: authModule.logoutUseCase,
      refreshSessionUseCase: authModule.refreshSessionUseCase,
      recoverFederatedSession:
          authModule.signInWithGoogleUseCase?.recoverLegacySession,
      trace: trace,
      beforeLogout: () async {
        await notificationsController?.beforeLogout();
      },
    );

    // Read the protected session while the remaining modules are constructed.
    unawaited(sessionController.restore());

    GraphQlClient authenticatedClient({
      Duration timeout = const Duration(seconds: 20),
      Object? Function()? sessionScope,
    }) => RefreshingGraphQlClient(
      inner: HttpGraphQlClient(
        endpoint: config.graphQlUrl,
        trace: trace,
        timeout: timeout,
      ),
      resolveAccessToken: sessionController.resolveAccessToken,
      sessionScope: sessionScope,
      trace: trace,
    );

    final brandingController = TenantBrandingController(
      client: authenticatedClient(),
      session: () {
        final value = sessionController.session;
        return value == null
            ? null
            : (ownerId: value.ownerId, accessToken: value.accessToken);
      },
    );
    final localStore = SerializedOfflineDocumentStore(
      createProductionOfflineStorage(),
    );
    OfflineIdentity? accountIdentity() {
      final session = sessionController.session;
      if (session == null) return null;
      return OfflineIdentity(
        scope: jsonEncode([config.graphQlUrl, session.ownerId, session.user]),
        ownerId: session.ownerId,
        userId: session.user,
      );
    }

    OfflineIdentity? workoutIdentity() {
      final session = sessionController.session;
      if (session?.canUsePersonalWorkouts != true) return null;
      return accountIdentity();
    }

    NotificationAccount? notificationAccount() {
      final session = sessionController.session;
      if (session == null) return null;
      return NotificationAccount(
        scope: jsonEncode([config.graphQlUrl, session.ownerId, session.user]),
        accessToken: session.accessToken,
        canRequest: DateTime.now().isBefore(session.refreshTokenExpiresAt),
        isTrainer: session.role == UserRole.trainer,
      );
    }

    notificationsModule = NotificationsModule.production(
      graphQlEndpoint: config.graphQlUrl,
      store: localStore,
      account: notificationAccount,
      trace: trace,
      graphQlClient: authenticatedClient(timeout: const Duration(seconds: 12)),
    );
    notificationsController = NotificationsController(
      repository: notificationsModule.repository,
      account: notificationAccount,
      push: FirebasePushDevice(initialize: initializeFirebase),
    );
    var accountGeneration = 0;
    final exercisesModule = ExerciseCatalogModule.production(
      graphQlEndpoint: config.graphQlUrl,
      accessTokenProvider: () => sessionController.session?.accessToken,
      queryClient: LocalFirstQueryClient(
        remote: authenticatedClient(
          sessionScope: () => (accountIdentity()?.scope, accountGeneration),
        ),
        store: localStore,
        scope: () => accountIdentity()?.scope,
        sessionGeneration: () => accountGeneration,
        freshFor: const Duration(seconds: 60),
        canRequest: () =>
            sessionController.session != null &&
            DateTime.now().isBefore(
              sessionController.session!.refreshTokenExpiresAt,
            ),
        cacheable: (document) => document.contains('query Exercises('),
        invalidatesCache: (document) =>
            document.contains('mutation UpdateExerciseVideo('),
      ),
    );
    final clientsModule = TrainerClientsModule.production(
      graphQlEndpoint: config.graphQlUrl,
      accessTokenProvider: () => sessionController.session?.accessToken,
      graphQlClient: authenticatedClient(),
    );
    final dashboardModule = TrainerDashboardModule.production(
      graphQlEndpoint: config.graphQlUrl,
      accessTokenProvider: () => sessionController.session?.accessToken,
      graphQlClient: authenticatedClient(),
    );
    final membershipModule = GymMembershipModule.production(
      graphQlEndpoint: config.graphQlUrl,
      accessTokenProvider: () => sessionController.session?.accessToken,
      graphQlClient: authenticatedClient(),
    );
    final membershipController = GymMembershipController(
      membershipModule.getMyMembership,
    );
    final productsModule = GymProductsModule.production(
      accessTokenProvider: () => sessionController.session?.accessToken,
      graphQlClient: authenticatedClient(
        sessionScope: () => (accountIdentity()?.scope, accountGeneration),
      ),
    );
    final productAvailability = ProductAvailabilityController(
      productsModule.products,
    );
    final workoutsModule = WorkoutsModule.production(
      graphQlEndpoint: config.graphQlUrl,
      accessTokenProvider: () => sessionController.session?.accessToken,
      trace: trace,
      localStore: localStore,
      identityProvider: workoutIdentity,
      catalogIdentityProvider: accountIdentity,
      canSynchronize: () {
        final session = sessionController.session;
        return session != null &&
            session.canUsePersonalWorkouts &&
            DateTime.now().isBefore(session.refreshTokenExpiresAt);
      },
      graphQlClient: authenticatedClient(
        sessionScope: () => (accountIdentity()?.scope, accountGeneration),
      ),
    );
    final workoutStore = WorkoutSessionStore(
      recordPerformance: workoutsModule.recordWorkoutPerformance,
      restAlert: PlatformRestAlert(preferences: localStore),
    );
    final myWorkouts = MyWorkoutsController(
      getMyWorkouts: workoutsModule.getMyWorkouts,
      getMyWorkoutSessions: workoutsModule.getMyWorkoutSessions,
      startWorkoutSession: workoutsModule.startWorkoutSession,
      pauseWorkoutSession: workoutsModule.pauseWorkoutSession,
      finishWorkoutSession: workoutsModule.finishWorkoutSession,
      refreshSnapshots: () =>
          workoutsModule.offlineRepository!.synchronize(refreshSnapshots: true),
      exerciseMetadataResolver: WorkoutExerciseMetadataResolver(
        getExercisesUseCase: exercisesModule.getExercisesUseCase,
      ),
    );
    final sync = OfflineSyncController(
      workoutsModule.offlineRepository!,
      onDataChanged: () {
        if (sessionController.session?.canUsePersonalWorkouts == true) {
          myWorkouts.load();
        }
      },
    );
    final payments = PaymentsModule.mercadoPago(
      graphQlUrl: config.graphQlUrl,
      publicKey: config.mercadoPagoPublicKey,
      accessTokenProvider: () => sessionController.session?.accessToken,
      graphQlClient: authenticatedClient(),
      useMobileStore: config.useStoreBilling,
    );
    String? activeAccountScope;
    void onAccountChanged() {
      final session = sessionController.session;
      final nextScope = session == null
          ? null
          : jsonEncode([config.graphQlUrl, session.ownerId, session.user]);
      if (nextScope == activeAccountScope) return;
      activeAccountScope = nextScope;
      final mobileStore = payments.mobileStore;
      mobileStore?.resetAccount();
      if (session?.canManageSubscription == true && mobileStore != null) {
        unawaited(mobileStore.load());
      }
      accountGeneration++;
      workoutsModule.trainingMethodsAccountChanged();
      workoutStore.reset();
      myWorkouts.clear();
      workoutsModule.offlineRepository!.accountChanged();
      notificationsModule.accountChanged();
      notificationsController!.accountChanged();
      brandingController.accountChanged();
      membershipController.accountChanged();
      productAvailability.accountChanged();
    }

    sessionController.addListener(onAccountChanged);
    onAccountChanged();
    return AppDependencies(
      appearanceStore: localStore,
      config: config,
      loginUseCase: authModule.loginUseCase,
      completeRequiredPasswordChange: authModule.completeRequiredPasswordChange,
      changeMyPassword: authModule.changeMyPassword,
      sessionController: sessionController,
      workoutSessionStore: workoutStore,
      offlineSyncController: sync,
      notificationsController: notificationsController,
      brandingController: brandingController,
      gymMembershipController: membershipController,
      gymProducts: productsModule.products,
      productAvailabilityController: productAvailability,
      internetAvailabilityController: internetAvailabilityController,
      getConfirmedWorkout: workoutsModule.getConfirmedWorkout,
      paymentsModule: payments,
      getWorkoutProgress: workoutsModule.getWorkoutProgress,
      getTrainerClientsUseCase: clientsModule.getTrainerClientsUseCase,
      getMyTrainersUseCase: clientsModule.getMyTrainersUseCase,
      getTrainerDashboardUseCase: dashboardModule.getTrainerDashboardUseCase,
      getExercisesUseCase: exercisesModule.getExercisesUseCase,
      updateExerciseVideoUseCase: exercisesModule.updateExerciseVideoUseCase,
      assignWorkoutUseCase: workoutsModule.assignWorkout,
      manageWorkouts: workoutsModule.manageWorkouts,
      loadTrainingMethods: workoutsModule.loadTrainingMethods,
      routineCalculations: workoutsModule.routineCalculations,
      loadTrainingTour: workoutsModule.loadTrainingTour,
      bodyMeasurements: workoutsModule.bodyMeasurements,
      saveTrainingMethod: workoutsModule.saveTrainingMethod,
      workoutWallpaperAccess: workoutsModule.wallpaperAccess,
      myWorkoutsController: myWorkouts,
      signInWithGoogleUseCase: authModule.signInWithGoogleUseCase,
      signInWithEmailUseCase: authModule.signInWithEmailUseCase,
      getFirebaseEmail: firebaseProvider == null
          ? null
          : (uid) async {
              await initializeFirebase();
              return firebaseProvider!.emailForUser(uid);
            },
      requestAccountDeletion: authModule.requestAccountDeletion,
      completeIndividualOnboardingUseCase:
          authModule.completeIndividualOnboardingUseCase,
      trace: trace,
      onDispose: () {
        sessionController.removeListener(onAccountChanged);
        clientsModule.dispose();
        dashboardModule.dispose();
        exercisesModule.dispose();
        workoutsModule.dispose();
        notificationsModule.dispose();
        authModule.dispose();
        accountEmailClient?.close();
        brandingController.dispose();
        membershipModule.dispose();
        productsModule.dispose();
      },
    );
  }

  final OfflineDocumentStore? appearanceStore;
  final AppConfig config;
  final LoginUseCase loginUseCase;
  final Future<bool> Function(String, String)? completeRequiredPasswordChange;
  final Future<bool> Function(String, String, String)? changeMyPassword;
  final Future<String> Function(String)? requestAccountDeletion;
  final SessionController sessionController;
  final WorkoutSessionStore workoutSessionStore;
  final MyWorkoutsController myWorkoutsController;
  final GetTrainerClientsUseCase getTrainerClientsUseCase;
  final GetMyTrainersUseCase getMyTrainersUseCase;
  final GetTrainerDashboardUseCase getTrainerDashboardUseCase;
  final GetExercisesUseCase getExercisesUseCase;
  final UpdateExerciseVideoUseCase updateExerciseVideoUseCase;
  final AssignWorkoutUseCase assignWorkoutUseCase;
  final GetWorkoutProgress? getWorkoutProgress;
  final WorkoutManagementPort? manageWorkouts;
  final LoadTrainingMethods? loadTrainingMethods;
  final RoutineCalculations? routineCalculations;
  final LoadTrainingTour? loadTrainingTour;
  final BodyMeasurements? bodyMeasurements;
  final SaveTrainingMethod? saveTrainingMethod;
  final WorkoutWallpaperAccess? workoutWallpaperAccess;
  final OfflineSyncController? offlineSyncController;
  final NotificationsController? notificationsController;
  final TenantBrandingController? brandingController;
  final GymMembershipController? gymMembershipController;
  final GymProducts? gymProducts;
  final ProductAvailabilityController? productAvailabilityController;
  final InternetAvailabilityController? internetAvailabilityController;
  final GetConfirmedWorkoutUseCase? getConfirmedWorkout;
  final SignInWithGoogleUseCase? signInWithGoogleUseCase;
  final SignInWithEmailUseCase? signInWithEmailUseCase;
  final FutureOr<String?> Function(String firebaseUid)? getFirebaseEmail;
  final CompleteIndividualOnboardingUseCase?
  completeIndividualOnboardingUseCase;
  final ApiTrace trace;
  final PaymentsModule paymentsModule;
  final void Function()? _onDispose;
  bool _isDisposed = false;

  bool get isDisposed => _isDisposed;

  CheckoutController createCheckoutController() => CheckoutController(
    payments: paymentsModule,
    checkoutEnabled: config.mercadoPagoPublicKey.trim().isNotEmpty,
  );

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    offlineSyncController?.dispose();
    notificationsController?.dispose();
    sessionController.dispose();
    workoutSessionStore.dispose();
    myWorkoutsController.dispose();
    gymMembershipController?.dispose();
    productAvailabilityController?.dispose();
    internetAvailabilityController?.dispose();
    paymentsModule.dispose();
    _onDispose?.call();
  }
}
