import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:intl/intl.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart'
    show WorkoutWallpaperAccess;

import '../../../../l10n/app_localizations.dart';
import '../widgets/training_overview.dart';
import '../../../auth/presentation/localization/auth_localizations.dart';
import '../../../settings/presentation/settings_page.dart';
import '../../../workout/application/my_workouts_controller.dart';
import '../../../workout/presentation/pages/workout_calendar_view.dart';
import '../../../../core/branding/tenant_branding_controller.dart';
import '../../../membership/application/gym_membership_controller.dart';
import '../../../membership/presentation/pages/my_gym_page.dart';
import '../../../membership/presentation/widgets/membership_expiration_notice.dart';
import '../../../products/application/product_availability_controller.dart';

class AdvisedDashboardPage extends StatefulWidget {
  const AdvisedDashboardPage({
    super.key,
    required this.session,
    required this.branding,
    required this.onLogout,
    required this.onOpenTodayWorkout,
    required this.onOpenMyProgress,
    required this.onOpenMyTrainer,
    required this.myWorkoutsController,
    this.onCreateRoutine,
    this.wallpaperAccess,
    this.onOpenPlans,
    this.onOpenInbox,
    this.onBodyCalendar,
    this.bodyMeasurementsEnabled,
    this.onOpenPushPreferences,
    this.onOpenPasswordChange,
    this.onRequestAccountDeletion,
    this.gymMembershipController,
    this.productAvailability,
    this.onOpenProducts,
  });

  final AuthSession session;
  final TenantBranding branding;
  final VoidCallback onLogout;
  final VoidCallback onOpenTodayWorkout;
  final VoidCallback onOpenMyProgress;
  final VoidCallback onOpenMyTrainer;
  final MyWorkoutsController myWorkoutsController;
  final WorkoutWallpaperAccess? wallpaperAccess;
  final VoidCallback? onCreateRoutine;
  final VoidCallback? onOpenPlans;
  final VoidCallback? onOpenInbox;
  final VoidCallback? onBodyCalendar;
  final Future<bool> Function()? bodyMeasurementsEnabled;
  final VoidCallback? onOpenPushPreferences;
  final VoidCallback? onOpenPasswordChange;
  final Future<String> Function()? onRequestAccountDeletion;
  final GymMembershipController? gymMembershipController;
  final ProductAvailabilityController? productAvailability;
  final VoidCallback? onOpenProducts;

  @override
  State<AdvisedDashboardPage> createState() => _AdvisedDashboardPageState();
}

class _AdvisedDashboardPageState extends State<AdvisedDashboardPage> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    widget.myWorkoutsController.addListener(_refreshView);
    widget.myWorkoutsController.load();
    if (!widget.session.isIndividualAccount) {
      widget.gymMembershipController?.addListener(_refreshView);
      widget.gymMembershipController?.load();
    }
    widget.productAvailability?.addListener(_refreshView);
    widget.productAvailability?.load();
  }

  @override
  void didUpdateWidget(covariant AdvisedDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.myWorkoutsController != widget.myWorkoutsController) {
      oldWidget.myWorkoutsController.removeListener(_refreshView);
      widget.myWorkoutsController.addListener(_refreshView);
      widget.myWorkoutsController.load();
    }
    final accountChanged =
        oldWidget.session.ownerId != widget.session.ownerId ||
        oldWidget.session.user != widget.session.user;
    if (oldWidget.gymMembershipController != widget.gymMembershipController ||
        accountChanged ||
        oldWidget.session.isIndividualAccount !=
            widget.session.isIndividualAccount) {
      oldWidget.gymMembershipController?.removeListener(_refreshView);
      if (!widget.session.isIndividualAccount) {
        widget.gymMembershipController?.addListener(_refreshView);
        widget.gymMembershipController?.load();
      }
      _selectedTab = 0;
    }
    if (oldWidget.productAvailability != widget.productAvailability ||
        accountChanged) {
      oldWidget.productAvailability?.removeListener(_refreshView);
      widget.productAvailability?.addListener(_refreshView);
      widget.productAvailability?.load();
    }
  }

  Future<void> _refresh() => Future.wait([
    widget.myWorkoutsController.refresh(),
    ?widget.productAvailability?.load(),
  ]);

  @override
  void dispose() {
    widget.myWorkoutsController.removeListener(_refreshView);
    widget.gymMembershipController?.removeListener(_refreshView);
    widget.productAvailability?.removeListener(_refreshView);
    super.dispose();
  }

  void _openGym() =>
      MyGymPage.open(context, membership: widget.gymMembershipController);

  void _refreshView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final completion = widget.myWorkoutsController.latestRecordedSetCompletion;
    final hasGym = !widget.session.isIndividualAccount;
    final membership = hasGym
        ? widget.gymMembershipController?.membership
        : null;
    final now = DateTime.now();
    final workouts = widget.myWorkoutsController;
    final todayItem =
        workouts.workouts.where((item) => item.hasActiveSession).firstOrNull ??
        workouts.workouts
            .where(
              (item) =>
                  item.isCurrentMonthPlan == true &&
                  (item.todayPlan?.exercises.isNotEmpty ?? false),
            )
            .firstOrNull;
    final pages = [
      RoleDashboardTemplate(
        appTitle: widget.branding.brandName,
        logoUrl: widget.branding.assets.logoUrl,
        fallbackLogo: const AssetImage('web/icons/Icon-192.png'),
        dashboardHeroUrl: widget.branding.assets.dashboardHeroUrl,
        logoutTooltip: l10n.logoutTooltip,
        greeting: widget.session.nickname?.trim().isNotEmpty == true
            ? l10n.greeting(widget.session.nickname!.trim())
            : l10n.homeTabLabel,
        roleLabel: l10n.roleLabel(widget.session.role),
        headline:
            '${DateFormat.MMMMEEEEd(Localizations.localeOf(context).toLanguageTag()).format(now)} · ${l10n.advisedHeadline}',
        quickActionsTitle: l10n.quickActionsTitle,
        onLogout: widget.onLogout,
        appBarActions: [
          if (widget.onOpenInbox case final openInbox?)
            IconButton(
              tooltip: l10n.notificationsTitle,
              onPressed: openInbox,
              icon: const Icon(Icons.notifications_outlined),
            ),
        ],
        onRefresh: _refresh,
        notice: membership != null && membership.shouldRemindAt(now)
            ? MembershipExpirationNotice(
                expiresOn: membership.expiresOn!,
                days: membership.daysUntilExpirationAt(now)!,
                brandName: widget.branding.brandName,
                onOpenGym: _openGym,
              )
            : null,
        accountActions: [
          if (hasGym)
            TextButton.icon(
              onPressed: _openGym,
              icon: const Icon(Icons.storefront_outlined),
              label: Text(l10n.myGymTabLabel),
            ),
          if (widget.onOpenPlans != null)
            TextButton.icon(
              onPressed: widget.onOpenPlans,
              icon: const Icon(Icons.workspace_premium_outlined),
              label: Text(l10n.plansTabLabel),
            ),
        ],
        overview: [
          TrainingOverview(
            today: now,
            completedDays: workouts.completedWorkoutDays,
            loading: workouts.isLoading && workouts.sessions.isEmpty,
            item: todayItem,
            onOpen: widget.onOpenTodayWorkout,
          ),
          GymSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.myProgressAction,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.myProgressActionDescription,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      onPressed: widget.onOpenMyProgress,
                    ),
                  ],
                ),
                LayoutBuilder(
                  builder: (context, bounds) {
                    final width = bounds.maxWidth < 270
                        ? bounds.maxWidth
                        : (bounds.maxWidth - 10) / 2;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: width,
                          child: GymCompactMetric(
                            labelMaxLines: 2,
                            icon: Icons.calendar_month_rounded,
                            value: '${workouts.completedWorkoutsCount}',
                            label: l10n.advisedWorkouts,
                          ),
                        ),
                        Tooltip(
                          message: l10n.advisedProgressLatestSession,
                          child: SizedBox(
                            width: width,
                            child: GymCompactMetric(
                              labelMaxLines: 2,
                              icon: Icons.insights_rounded,
                              value: completion == null
                                  ? l10n.advisedProgressNoData
                                  : NumberFormat.percentPattern(
                                      Localizations.localeOf(
                                        context,
                                      ).toLanguageTag(),
                                    ).format(completion),
                              label: l10n.advisedProgress,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (completion != null) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: completion,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ],
            ),
          ),
        ],
        metrics: const [],
        content: [
          if (widget.onCreateRoutine != null)
            DashboardActionTile(
              title: l10n.selfCreateRoutineAction,
              subtitle: l10n.selfCreateRoutineActionDescription,
              icon: Icons.edit_calendar_rounded,
              onTap: widget.onCreateRoutine!,
            ),
          DashboardActionTile(
            title: l10n.myTrainerAction,
            subtitle: l10n.myTrainerActionDescription,
            icon: Icons.sports_rounded,
            onTap: widget.onOpenMyTrainer,
          ),
          if (widget.onOpenProducts != null &&
              widget.productAvailability?.available == true)
            DashboardActionTile(
              title: l10n.productsTitle,
              subtitle: l10n.productsActionDescription(
                widget.branding.brandName,
              ),
              icon: Icons.shopping_bag_outlined,
              onTap: widget.onOpenProducts,
            ),
        ],
      ),
      WorkoutCalendarView(
        onBodyCalendar: widget.onBodyCalendar,
        bodyMeasurementsEnabled: widget.bodyMeasurementsEnabled,
        controller: widget.myWorkoutsController,
        wallpaperAccess: widget.wallpaperAccess,
        onLogout: widget.onLogout,
      ),
      SettingsPage(
        roleLabel: l10n.roleLabel(widget.session.role),
        plan: widget.session.isIndividualAccount ? widget.session.plan : null,
        onOpenGym: hasGym ? _openGym : null,
        onOpenPlans: widget.onOpenPlans,
        nickname: widget.session.nickname,
        onRequestAccountDeletion: widget.onRequestAccountDeletion,
        onLogout: widget.onLogout,
        onOpenPushPreferences: widget.onOpenPushPreferences,
        onOpenPasswordChange: widget.onOpenPasswordChange,
      ),
    ];
    final settingsIndex = pages.length - 1;

    return Scaffold(
      body: IndexedStack(index: _selectedTab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedTab == settingsIndex
            ? 4
            : _selectedTab == 1
            ? 3
            : 0,
        onTap: (index) {
          switch (index) {
            case 1:
              widget.onOpenMyProgress();
              return;
            case 2:
              widget.onOpenTodayWorkout();
              return;
            case 3:
              setState(() => _selectedTab = 1);
              return;
            case 4:
              setState(() => _selectedTab = settingsIndex);
              return;
            default:
              setState(() => _selectedTab = 0);
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: l10n.homeTabLabel,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.insights_rounded),
            label: l10n.progressNavigation,
          ),
          BottomNavigationBarItem(
            icon: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 3,
                ),
                child: Icon(
                  Icons.fitness_center_rounded,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            label: l10n.trainNavigation,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_today_rounded),
            label: l10n.calendarTabLabel,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.settingsTabLabel,
          ),
        ],
      ),
    );
  }
}
