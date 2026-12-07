import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_offline/gymsas_offline.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

import '../l10n/app_localizations.dart';
import '../core/branding/tenant_branding_controller.dart';
import '../core/connectivity/internet_availability_controller.dart';
import 'app_dependencies.dart';
import '../features/workout/presentation/widgets/training_method_scope.dart';
import 'navigation/gym_router.dart';

class GymApp extends StatefulWidget {
  const GymApp({super.key, required this.dependencies, this.locale});

  final AppDependencies dependencies;
  final Locale? locale;

  @override
  State<GymApp> createState() => _GymAppState();
}

class _GymAppState extends State<GymApp> {
  late final GymRouterDelegate _routerDelegate;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _routerDelegate = GymRouterDelegate(dependencies: widget.dependencies);
    final session = widget.dependencies.sessionController;
    _lifecycle = AppLifecycleListener(onResume: session.checkTenantAccess);
    unawaited(session.restore());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.dependencies.offlineSyncController?.start();
      widget.dependencies.internetAvailabilityController?.start();
      widget.dependencies.notificationsController?.start();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _routerDelegate.dispose();
    widget.dependencies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final branding = widget.dependencies.brandingController;
    if (branding != null) {
      return AnimatedBuilder(
        animation: branding,
        builder: (context, _) => _buildApp(),
      );
    }
    return _buildApp();
  }

  Widget _buildApp() {
    final tenantBranding = widget.dependencies.brandingController?.branding;
    return MaterialApp.router(
      onGenerateTitle: (context) =>
          tenantBranding?.brandName ?? AppLocalizations.of(context).appTitle,
      locale: widget.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(
        palette: tenantBranding?.toAppColors() ?? AppColors.defaultPalette,
      ),
      builder: (context, child) {
        child = TenantBrandingScope(
          branding: tenantBranding ?? TenantBranding.defaults,
          child: child!,
        );
        final loadMethods = widget.dependencies.loadTrainingMethods;
        if (loadMethods != null) {
          child = TrainingMethodScope(
            load: loadMethods,
            saveForCurrentTrainer: () {
              final session = widget.dependencies.sessionController.session;
              final save = widget.dependencies.saveTrainingMethod;
              if (session == null ||
                  save == null ||
                  session.role != UserRole.trainer ||
                  session.source != UserSource.mobileApp ||
                  session.isIndividualAccount) {
                return null;
              }
              return (draft, {original}) async {
                final current = widget.dependencies.sessionController.session;
                if (current == null ||
                    current.ownerId != session.ownerId ||
                    current.user != session.user ||
                    current.role != UserRole.trainer ||
                    current.source != UserSource.mobileApp ||
                    current.isIndividualAccount) {
                  throw StateError('Training method editor session changed');
                }
                return save(draft, original: original);
              };
            },
            child: child,
          );
        }
        final internetAvailability =
            widget.dependencies.internetAvailabilityController;
        if (internetAvailability != null) {
          child = InternetAvailabilityScope(
            availability: internetAvailability,
            child: child,
          );
        }
        final sync = widget.dependencies.offlineSyncController;
        if (sync == null) return child;
        return AnimatedBuilder(
          animation: sync,
          builder: (context, _) {
            final state = sync.state;
            final l10n = AppLocalizations.of(context);
            if (widget.dependencies.sessionController.session == null ||
                (state.phase == OfflineSyncPhase.ready && state.pending == 0)) {
              return child!;
            }
            final message = switch (state.phase) {
              OfflineSyncPhase.ready => l10n.offlinePending(state.pending),
              OfflineSyncPhase.syncing => l10n.offlineSyncing,
              OfflineSyncPhase.offline => l10n.offlineDisconnected,
              OfflineSyncPhase.authenticationRequired =>
                l10n.offlineAuthRequired,
              OfflineSyncPhase.conflict => l10n.offlineConflict,
              OfflineSyncPhase.storageError => l10n.offlineStorageError,
            };
            final auth = state.phase == OfflineSyncPhase.authenticationRequired;
            return Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: GymSyncStatus(
                    message: message,
                    busy: state.phase == OfflineSyncPhase.syncing,
                    warning:
                        state.phase == OfflineSyncPhase.conflict ||
                        state.phase == OfflineSyncPhase.storageError,
                    actionLabel: auth ? l10n.offlineSignIn : l10n.offlineRetry,
                    onAction: () => unawaited(
                      () async {
                        if (auth) {
                          await widget.dependencies.sessionController.logout();
                        } else {
                          if (state.phase == OfflineSyncPhase.storageError) {
                            await widget.dependencies.workoutSessionStore
                                .flushPerformance();
                          }
                          await sync.retry();
                        }
                      }().catchError((Object _) {}),
                    ),
                  ),
                ),
                Expanded(child: child!),
              ],
            );
          },
        );
      },
      routerDelegate: _routerDelegate,
      routeInformationParser: const GymRouteInformationParser(),
    );
  }
}
