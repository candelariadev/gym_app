import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart' show Workout;
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../../l10n/app_localizations.dart';

import '../../features/auth/presentation/controllers/login_form_controller.dart';
import '../../features/auth/presentation/controllers/federated_auth_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/required_password_change_form.dart';
import '../../features/auth/presentation/pages/individual_onboarding_page.dart';
import '../../features/coach/presentation/pages/coach_assign_routine_page.dart';
import '../../features/coach/presentation/pages/coach_client_profile_page.dart';
import '../../features/coach/presentation/pages/coach_clients_page.dart';
import '../../features/coach/presentation/pages/coach_create_routine_page.dart';
import '../../features/coach/presentation/pages/coach_exercise_library_page.dart';
import '../../features/coach/presentation/pages/coach_routine_detail_page.dart';
import '../../features/dashboard/presentation/pages/advised_dashboard_page.dart';
import '../../features/advised/presentation/pages/my_progress_page.dart';
import '../../features/advised/presentation/pages/body_measurements_page.dart';
import '../../features/advised/presentation/pages/my_trainers_page.dart';
import '../../features/advised/presentation/pages/my_trainer_detail_page.dart';
import '../../features/dashboard/presentation/pages/trainer_dashboard_page.dart';
import '../../features/workout/domain/workout_session_data.dart';
import '../../features/workout/presentation/pages/workout_session_page.dart';
import '../../features/workout/presentation/pages/workout_today_page.dart';
import '../../features/payments/presentation/pages/plans_checkout_page.dart';
import '../../features/products/presentation/pages/products_page.dart';
import '../../shared/infrastructure/privacy_notice_source.dart';
import '../../shared/presentation/pages/privacy_notice_page.dart';
import '../app_dependencies.dart';
import '../../core/branding/tenant_branding_controller.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/notifications/presentation/notification_inbox_page.dart';
import '../../features/notifications/presentation/notification_routine_page.dart';
import 'package:gymsas_notifications/gymsas_notifications.dart';

enum GymRoutePath {
  loading('/'),
  login('/login'),
  onboarding('/onboarding'),
  trainer('/trainer'),
  advised('/advised');

  const GymRoutePath(this.location);

  final String location;
}

class GymRouteInformationParser extends RouteInformationParser<GymRoutePath> {
  const GymRouteInformationParser();

  @override
  Future<GymRoutePath> parseRouteInformation(
    RouteInformation routeInformation,
  ) {
    final path = routeInformation.uri.path;
    final route = GymRoutePath.values.firstWhere(
      (candidate) => candidate.location == path,
      orElse: () => GymRoutePath.login,
    );
    return SynchronousFuture(route);
  }

  @override
  RouteInformation? restoreRouteInformation(GymRoutePath configuration) {
    return RouteInformation(uri: Uri(path: configuration.location));
  }
}

class GymRouterDelegate extends RouterDelegate<GymRoutePath>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<GymRoutePath> {
  GymRouterDelegate({required AppDependencies dependencies})
    : _dependencies = dependencies,
      _loginController = LoginFormController(
        loginUseCase: dependencies.loginUseCase,
      ),
      _federatedController =
          (dependencies.signInWithGoogleUseCase == null &&
                  dependencies.signInWithEmailUseCase == null) ||
              dependencies.completeIndividualOnboardingUseCase == null
          ? null
          : FederatedAuthController(
              dependencies.signInWithGoogleUseCase,
              dependencies.completeIndividualOnboardingUseCase!,
              dependencies.trace,
              emailSignIn: dependencies.signInWithEmailUseCase,
            ) {
    _dependencies.sessionController.addListener(_onSessionChanged);
    _dependencies.notificationsController?.addListener(_onNotificationChanged);
    _federatedController?.addListener(_onFederatedFlowChanged);
  }

  final AppDependencies _dependencies;
  final LoginFormController _loginController;
  final FederatedAuthController? _federatedController;

  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  GymRoutePath? _lastTracedRoute;
  String? _lastSessionIdentity;

  @override
  GlobalKey<NavigatorState> get navigatorKey => _navigatorKey;

  @override
  GymRoutePath get currentConfiguration {
    final controller = _dependencies.sessionController;
    if (controller.isRestoring) return GymRoutePath.loading;
    if (_federatedController?.needsOnboarding == true &&
        controller.session == null) {
      return GymRoutePath.onboarding;
    }
    return switch (controller.session?.role) {
      UserRole.trainer => GymRoutePath.trainer,
      UserRole.advised => GymRoutePath.advised,
      null => GymRoutePath.login,
    };
  }

  @override
  Widget build(BuildContext context) {
    final controller = _dependencies.sessionController;
    final session = controller.session;
    final route = currentConfiguration;
    if (_lastTracedRoute != route) {
      _lastTracedRoute = route;
      _dependencies.trace.record('navigation_route_resolved', {
        'route': route.location,
        'role': session?.role.backendValue,
      });
    }
    final page = switch (route) {
      GymRoutePath.loading => MaterialPage<void>(
        key: const ValueKey('loading'),
        name: '/',
        child: Scaffold(
          body: Center(
            child: GymLoadingStatus(
              label: AppLocalizations.of(context).sessionRestoring,
            ),
          ),
        ),
      ),
      GymRoutePath.login => MaterialPage<void>(
        key: const ValueKey('login'),
        name: '/login',
        child: LoginPage(
          controller: _loginController,
          onAuthenticated: controller.authenticated,
          completeRequiredPasswordChange:
              _dependencies.completeRequiredPasswordChange,
          federatedController: _federatedController,
        ),
      ),
      GymRoutePath.onboarding => MaterialPage<void>(
        key: const ValueKey('individual-onboarding'),
        name: '/onboarding',
        child: IndividualOnboardingPage(
          controller: _federatedController!,
          onAuthenticated: controller.authenticated,
        ),
      ),
      GymRoutePath.trainer => MaterialPage<void>(
        key: ValueKey((
          'trainer',
          session!.ownerId,
          session.user,
          session.isIndividualAccount,
        )),
        name: '/trainer',
        child: TrainerDashboardPage(
          bodyMeasurementsEnabled: _dependencies.bodyMeasurements?.enabled,
          onBodyCalendar:
              session.isIndividualAccount &&
                  _dependencies.bodyMeasurements != null
              ? () => _pushNamed(BodyMeasurementsPage.routeName)
              : null,
          session: session,
          branding:
              _dependencies.brandingController?.branding ??
              TenantBranding.defaults,
          getTrainerDashboard: _dependencies.getTrainerDashboardUseCase,
          onLogout: controller.logout,
          onRequestAccountDeletion: _accountDeletionFor(session),
          onOpenClients: () => _pushNamed(CoachClientsPage.routeName),
          onCreateRoutine: () => _pushNamed(CoachCreateRoutinePage.routeName),
          onOpenExerciseCatalog: () =>
              _pushNamed(CoachExerciseLibraryPage.routeName),
          onOpenInbox: _dependencies.notificationsController == null
              ? null
              : () => _pushNamed(NotificationInboxPage.routeName),
          onOpenPushPreferences: _dependencies.notificationsController == null
              ? null
              : () => _pushNamed(NotificationsPage.routeName),
        ),
      ),
      GymRoutePath.advised => MaterialPage<void>(
        key: ValueKey((
          'advised',
          session!.ownerId,
          session.user,
          session.isIndividualAccount,
        )),
        name: '/advised',
        child: AdvisedDashboardPage(
          bodyMeasurementsEnabled: _dependencies.bodyMeasurements?.enabled,
          onBodyCalendar: _dependencies.bodyMeasurements == null
              ? null
              : () => _pushNamed(BodyMeasurementsPage.routeName),
          session: session,
          branding:
              _dependencies.brandingController?.branding ??
              TenantBranding.defaults,
          onLogout: controller.logout,
          onRequestAccountDeletion: _accountDeletionFor(session),
          onOpenTodayWorkout: () => _pushNamed(WorkoutTodayPage.routeName),
          onOpenMyProgress: () => _pushNamed(MyProgressPage.routeName),
          onOpenMyTrainer: () => _pushNamed(MyTrainersPage.routeName),
          onOpenPasswordChange:
              session.isIndividualAccount ||
                  session.authProvider == 'FIREBASE' ||
                  _dependencies.changeMyPassword == null
              ? null
              : () => _openPasswordChange(session),
          onCreateRoutine: session.isIndividualAccount
              ? () => _pushNamed(CoachCreateRoutinePage.routeName)
              : null,
          onOpenPlans: session.canManageSubscription
              ? () => _pushNamed(PlansCheckoutPage.routeName)
              : null,
          myWorkoutsController: _dependencies.myWorkoutsController,
          wallpaperAccess: _dependencies.workoutWallpaperAccess,
          gymMembershipController: session.isIndividualAccount
              ? null
              : _dependencies.gymMembershipController,
          productAvailability: session.isIndividualAccount
              ? null
              : _dependencies.productAvailabilityController,
          onOpenProducts: () => _pushNamed(ProductsPage.routeName),
          onOpenInbox: _dependencies.notificationsController == null
              ? null
              : () => _pushNamed(NotificationInboxPage.routeName),
          onOpenPushPreferences: _dependencies.notificationsController == null
              ? null
              : () => _pushNamed(NotificationsPage.routeName),
        ),
      ),
    };

    return Navigator(
      key: navigatorKey,
      pages: [page],
      onGenerateRoute: _onGenerateFeatureRoute,
      onDidRemovePage: (_) {},
    );
  }

  @override
  Future<void> setNewRoutePath(GymRoutePath configuration) {
    // Session state is the route guard. A URL cannot grant another role.
    return SynchronousFuture(null);
  }

  @override
  Future<bool> popRoute() =>
      _navigatorKey.currentState?.maybePop() ?? SynchronousFuture(false);

  Route<dynamic>? _onGenerateFeatureRoute(RouteSettings settings) {
    final session = _dependencies.sessionController.session;
    final role = session?.role;
    final notifications = _dependencies.notificationsController;
    if (settings.name == NotificationInboxPage.routeName &&
        session != null &&
        notifications != null) {
      return MaterialPageRoute<dynamic>(
        settings: settings,
        builder: (_) => NotificationInboxPage(
          repository: notifications.repository,
          onOpenRoutine:
              role == UserRole.advised &&
                  _dependencies.getConfirmedWorkout != null
              ? (reference) => _pushNamed(
                  NotificationRoutinePage.routeName,
                  arguments: reference,
                )
              : null,
        ),
      );
    }
    if (settings.name == NotificationsPage.routeName &&
        session != null &&
        _dependencies.notificationsController != null) {
      return MaterialPageRoute<dynamic>(
        builder: (_) => NotificationsPage(
          controller: _dependencies.notificationsController!,
        ),
        settings: settings,
      );
    }
    if (settings.name == NotificationRoutinePage.routeName &&
        role == UserRole.advised &&
        settings.arguments is PushRoutineReference &&
        _dependencies.getConfirmedWorkout != null) {
      final reference = settings.arguments as PushRoutineReference;
      return MaterialPageRoute<dynamic>(
        builder: (_) => NotificationRoutinePage(
          getExercisesUseCase: _dependencies.getExercisesUseCase,
          routineId: reference.routineId,
          verify: _dependencies.getConfirmedWorkout!,
          canVerify: () =>
              identical(session, _dependencies.sessionController.session) &&
              session?.isExpired == false,
        ),
        settings: settings,
      );
    }
    if (settings.name == BodyMeasurementsPage.routeName &&
        session != null &&
        (role == UserRole.advised || session.isIndividualAccount) &&
        _dependencies.bodyMeasurements != null) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            BodyMeasurementsPage(repository: _dependencies.bodyMeasurements!),
      );
    }
    if (settings.name == ProductsPage.routeName) {
      final products = _dependencies.gymProducts;
      if (products == null ||
          role != UserRole.advised ||
          session == null ||
          session.isIndividualAccount) {
        return null;
      }
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => ProductsPage(products: products),
      );
    }
    if (settings.name == PrivacyNoticePage.routeName) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            const PrivacyNoticePage(loadPublished: loadPublishedPrivacyNotice),
      );
    }
    if (settings.name == PlansCheckoutPage.routeName) {
      if (session == null || !session.canManageSubscription) return null;
      final lookup = _dependencies.getFirebaseEmail;
      return MaterialPageRoute<dynamic>(
        builder: (_) => PlansCheckoutPage(
          controller: _dependencies.createCheckoutController(),
          initialEmail: session.firebaseEmail,
          lookupEmail: lookup == null
              ? null
              : () async => lookup(session.firebaseUid!),
        ),
        settings: settings,
      );
    }
    final workout = settings.arguments;
    final management = _dependencies.manageWorkouts;
    bool sameWorkoutAccount() {
      final current = _dependencies.sessionController.session;
      return current != null &&
          current.ownerId == session?.ownerId &&
          current.user == session?.user &&
          current.role == session?.role &&
          current.isIndividualAccount == session?.isIndividualAccount &&
          current.canManageSubscription == session?.canManageSubscription;
    }

    Future<void> reloadPersonalRoutines() async {
      if (sameWorkoutAccount()) {
        await _dependencies.myWorkoutsController.refresh();
      }
    }

    if (settings.name == CoachCreateRoutinePage.routeName &&
        workout is Workout) {
      if (session == null ||
          management == null ||
          workout.callerId != session.user ||
          !(role == UserRole.trainer ||
              (session.canManageSubscription &&
                  workout.userId == session.user))) {
        return null;
      }
      return MaterialPageRoute<bool>(
        settings: settings,
        builder: (_) => CoachCreateRoutinePage(
          routineCalculations: _dependencies.routineCalculations,
          loadTrainingTour: _dependencies.loadTrainingTour,
          getExercisesUseCase: _dependencies.getExercisesUseCase,
          editing: workout,
          manageWorkouts: management,
          isCurrentAccount: sameWorkoutAccount,
        ),
      );
    }
    final builder = switch ((role, settings.name)) {
      (UserRole.trainer, CoachClientProfilePage.routeName) =>
        (_) => CoachClientProfilePage(
          getTrainerClients: _dependencies.getTrainerClientsUseCase,
          manageWorkouts: management,
          trainerUserId: session?.user,
        ),
      (UserRole.trainer, CoachClientsPage.routeName) => (_) => CoachClientsPage(
        getTrainerClients: _dependencies.getTrainerClientsUseCase,
      ),
      (UserRole.trainer, CoachCreateRoutinePage.routeName) =>
        (_) => CoachCreateRoutinePage(
          routineCalculations: _dependencies.routineCalculations,
          loadTrainingTour: _dependencies.loadTrainingTour,
          getExercisesUseCase: _dependencies.getExercisesUseCase,
          selfAssignWorkout: session?.isIndividualAccount == true
              ? _dependencies.assignWorkoutUseCase
              : null,
          selfUserId: session?.isIndividualAccount == true
              ? session!.user
              : null,
          isCurrentAccount: session?.isIndividualAccount == true
              ? sameWorkoutAccount
              : null,
          onSelfRoutineSaved: session?.isIndividualAccount == true
              ? reloadPersonalRoutines
              : null,
        ),
      (UserRole.advised, CoachCreateRoutinePage.routeName)
          when session?.isIndividualAccount == true =>
        (_) => CoachCreateRoutinePage(
          routineCalculations: _dependencies.routineCalculations,
          loadTrainingTour: _dependencies.loadTrainingTour,
          getExercisesUseCase: _dependencies.getExercisesUseCase,
          selfAssignWorkout: _dependencies.assignWorkoutUseCase,
          selfUserId: session!.user,
          isCurrentAccount: sameWorkoutAccount,
          onSelfRoutineSaved: reloadPersonalRoutines,
        ),
      (UserRole.trainer, CoachAssignRoutinePage.routeName) =>
        (_) => CoachAssignRoutinePage(
          getTrainerClients: _dependencies.getTrainerClientsUseCase,
          assignWorkout: _dependencies.assignWorkoutUseCase,
          notifications: _dependencies.notificationsController,
          isCurrentAccount: () =>
              identical(session, _dependencies.sessionController.session),
        ),
      (UserRole.trainer, CoachExerciseLibraryPage.routeName) =>
        (_) => CoachExerciseLibraryPage(
          getExercisesUseCase: _dependencies.getExercisesUseCase,
          updateExerciseVideoUseCase: _dependencies.updateExerciseVideoUseCase,
          selectionMode: settings.arguments == true,
        ),
      (UserRole.advised, CoachExerciseLibraryPage.routeName)
          when session?.isIndividualAccount == true =>
        (_) => CoachExerciseLibraryPage(
          getExercisesUseCase: _dependencies.getExercisesUseCase,
          selectionMode: settings.arguments == true,
        ),
      (UserRole.trainer, CoachRoutineDetailPage.routeName) =>
        (_) => CoachRoutineDetailPage(
          getExercisesUseCase: _dependencies.getExercisesUseCase,
          manageWorkouts: management,
          trainerUserId: session?.user,
        ),
      (UserRole.advised, WorkoutTodayPage.routeName) => (_) => WorkoutTodayPage(
        loadTrainingTour: _dependencies.loadTrainingTour,
        myWorkoutsController: _dependencies.myWorkoutsController,
        manageWorkouts: session?.canManageSubscription == true
            ? management
            : null,
        selfUserId: session?.canManageSubscription == true
            ? session?.user
            : null,
        store: _dependencies.workoutSessionStore,
      ),
      (UserRole.advised, MyProgressPage.routeName) => (_) => MyProgressPage(
        getProgress: _dependencies.getWorkoutProgress,
        myWorkoutsController: _dependencies.myWorkoutsController,
      ),
      (UserRole.advised, WorkoutSessionPage.routeName) =>
        (_) => WorkoutSessionPage(
          wallpaperAccess: _dependencies.workoutWallpaperAccess,
          store: _dependencies.workoutSessionStore,
          finishOnOpen: switch (settings.arguments) {
            WorkoutExerciseArgs(:final finishOnOpen) => finishOnOpen,
            _ => false,
          },
          onPauseSession: (id) async {
            try {
              await _dependencies.workoutSessionStore.flushPerformance();
            } on Object {
              return false;
            }
            return _dependencies.myWorkoutsController.pauseSession(id);
          },
          onFinishSession: (id) async {
            try {
              await _dependencies.workoutSessionStore.flushPerformance();
            } on Object {
              return false;
            }
            return _dependencies.myWorkoutsController.finishSession(id);
          },
        ),
      (UserRole.advised, MyTrainersPage.routeName) => (_) => MyTrainersPage(
        getMyTrainers: _dependencies.getMyTrainersUseCase,
      ),
      (UserRole.advised, MyTrainerDetailPage.routeName) =>
        (_) => const MyTrainerDetailPage(),
      _ => null,
    };

    if (builder == null) return null;
    return MaterialPageRoute<dynamic>(builder: builder, settings: settings);
  }

  void _pushNamed(String routeName, {Object? arguments}) {
    _navigatorKey.currentState?.pushNamed(routeName, arguments: arguments);
  }

  Future<String> Function()? _accountDeletionFor(AuthSession session) {
    final request = _dependencies.requestAccountDeletion;
    if (request == null) return null;
    final controller = _dependencies.sessionController;
    bool isSameAccount() {
      final current = controller.session;
      return current?.ownerId == session.ownerId &&
          current?.user == session.user &&
          current?.source == session.source;
    }

    return () async {
      if (!isSameAccount()) {
        throw const AuthException(AuthErrorCode.invalidSession);
      }
      final token = await controller.resolveAccessToken(false, null);
      if (token == null || !isSameAccount()) {
        throw const AuthException(AuthErrorCode.invalidSession);
      }
      return request(token);
    };
  }

  Future<void> _openPasswordChange(AuthSession session) async {
    final navigator = _navigatorKey.currentState;
    final changePassword = _dependencies.changeMyPassword;
    final controller = _dependencies.sessionController;
    if (navigator == null || changePassword == null) return;

    bool isSameAccount() {
      final current = controller.session;
      return current?.ownerId == session.ownerId &&
          current?.user == session.user &&
          current?.source == session.source;
    }

    final notice = await navigator.push<String>(
      MaterialPageRoute(
        builder: (context) => RequiredPasswordChangeForm.own(
          save: (currentPassword, newPassword) async {
            if (!isSameAccount()) {
              throw const AuthException(AuthErrorCode.invalidSession);
            }
            final token = await controller.resolveAccessToken(false, null);
            if (!isSameAccount()) {
              throw const AuthException(AuthErrorCode.invalidSession);
            }
            if (token == null) {
              throw const AuthException(AuthErrorCode.network);
            }
            return changePassword(token, currentPassword, newPassword);
          },
          onDone: (notice) {
            final route = ModalRoute.of<String>(context);
            if (route == null || !route.isActive) return;
            if (route.isCurrent) {
              navigator.pop(notice);
            } else {
              navigator.removeRoute(route, notice);
            }
          },
        ),
      ),
    );
    if (notice == null || !navigator.mounted || !isSameAccount()) return;
    ScaffoldMessenger.of(
      navigator.context,
    ).showSnackBar(SnackBar(content: Text(notice)));
    await controller.logout();
  }

  void _onSessionChanged() {
    final session = _dependencies.sessionController.session;
    final nextIdentity = session == null
        ? null
        : '${session.ownerId}\u0000${session.user}\u0000${session.role.backendValue}\u0000${session.canManageSubscription}';
    final identityChanged = nextIdentity != _lastSessionIdentity;
    _lastSessionIdentity = nextIdentity;
    if (session == null) {
      _dependencies.workoutSessionStore.reset();
      _dependencies.myWorkoutsController.clear();
    }
    if (identityChanged) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    notifyListeners();
    _onNotificationChanged();
  }

  void _onNotificationChanged() {
    if (_dependencies.sessionController.isRestoring) return;
    final reference = _dependencies.notificationsController?.takeOpen();
    if (reference == null) return;
    final session = _dependencies.sessionController.session;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final current = _dependencies.sessionController.session;
      if (session?.role == UserRole.advised &&
          current?.role == UserRole.advised &&
          current?.ownerId == session?.ownerId &&
          current?.user == session?.user) {
        _pushNamed(NotificationRoutinePage.routeName, arguments: reference);
      }
    });
  }

  void _onFederatedFlowChanged() => notifyListeners();

  @override
  void dispose() {
    _dependencies.sessionController.removeListener(_onSessionChanged);
    _dependencies.notificationsController?.removeListener(
      _onNotificationChanged,
    );
    _federatedController?.removeListener(_onFederatedFlowChanged);
    _federatedController?.dispose();
    _loginController.dispose();
    super.dispose();
  }
}
