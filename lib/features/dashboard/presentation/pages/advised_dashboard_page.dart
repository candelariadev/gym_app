import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:intl/intl.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart'
    show WorkoutWallpaperAccess;

import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/localization/auth_localizations.dart';
import '../../../settings/presentation/settings_page.dart';
import '../../../workout/application/my_workouts_controller.dart';
import '../../../workout/presentation/pages/workout_calendar_view.dart';
import '../../../../core/branding/tenant_branding_controller.dart';
import '../../../membership/application/gym_membership_controller.dart';
import '../../../membership/presentation/pages/my_gym_page.dart';
import '../../../membership/presentation/widgets/membership_expiration_notice.dart';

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
    this.onOpenPushPreferences,
    this.onOpenPasswordChange,
    this.onRequestAccountDeletion,
    this.gymMembershipController,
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
  final VoidCallback? onOpenPushPreferences;
  final VoidCallback? onOpenPasswordChange;
  final Future<String> Function()? onRequestAccountDeletion;
  final GymMembershipController? gymMembershipController;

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
  }

  @override
  void dispose() {
    widget.myWorkoutsController.removeListener(_refreshView);
    widget.gymMembershipController?.removeListener(_refreshView);
    super.dispose();
  }

  void _refreshView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final completion = widget.myWorkoutsController.latestRecordedSetCompletion;
    final hasGym =
        !widget.session.isIndividualAccount &&
        widget.gymMembershipController != null;
    final membership = hasGym
        ? widget.gymMembershipController?.membership
        : null;
    final now = DateTime.now();
    final pages = [
      RoleDashboardTemplate(
        appTitle: widget.branding.brandName,
        logoUrl: widget.branding.assets.logoUrl,
        dashboardHeroUrl: widget.branding.assets.dashboardHeroUrl,
        logoutTooltip: l10n.logoutTooltip,
        greeting: l10n.greeting(widget.session.displayName),
        roleLabel: l10n.roleLabel(widget.session.role),
        headline: l10n.advisedHeadline,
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
        onRefresh: widget.myWorkoutsController.refresh,
        notice: membership != null && membership.shouldRemindAt(now)
            ? MembershipExpirationNotice(
                expiresOn: membership.expiresOn!,
                days: membership.daysUntilExpirationAt(now)!,
                brandName: widget.branding.brandName,
                onOpenGym: () => setState(() => _selectedTab = 2),
              )
            : null,
        metrics: [
          MetricCard(
            label: l10n.advisedWorkouts,
            value: '${widget.myWorkoutsController.completedWorkoutsCount}',
            icon: Icons.calendar_month_rounded,
            color: const Color(0xFF5B5CF6),
          ),
          MetricCard(
            label: l10n.advisedWeeklyStreak,
            value: l10n.metricUnavailable,
            icon: Icons.local_fire_department_rounded,
            color: const Color(0xFFF05A47),
          ),
          Tooltip(
            message: l10n.advisedProgressLatestSession,
            child: MetricCard(
              label: l10n.advisedProgress,
              value: completion == null
                  ? l10n.advisedProgressNoData
                  : NumberFormat.percentPattern(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(completion),
              icon: Icons.trending_up_rounded,
              color: const Color(0xFF0C9B75),
            ),
          ),
        ],
        content: [
          DashboardActionTile(
            title: l10n.todayWorkoutAction,
            subtitle: l10n.todayWorkoutActionDescription,
            icon: Icons.play_circle_outline_rounded,
            onTap: widget.onOpenTodayWorkout,
          ),
          if (widget.onCreateRoutine != null)
            DashboardActionTile(
              title: l10n.selfCreateRoutineAction,
              subtitle: l10n.selfCreateRoutineActionDescription,
              icon: Icons.edit_calendar_rounded,
              onTap: widget.onCreateRoutine!,
            ),
          DashboardActionTile(
            title: l10n.myProgressAction,
            subtitle: l10n.myProgressActionDescription,
            icon: Icons.insights_rounded,
            onTap: widget.onOpenMyProgress,
          ),
          DashboardActionTile(
            title: l10n.myTrainerAction,
            subtitle: l10n.myTrainerActionDescription,
            icon: Icons.sports_rounded,
            onTap: widget.onOpenMyTrainer,
          ),
        ],
      ),
      WorkoutCalendarView(
        controller: widget.myWorkoutsController,
        wallpaperAccess: widget.wallpaperAccess,
        onLogout: widget.onLogout,
      ),
      if (hasGym)
        MyGymPage(
          branding: widget.branding,
          controller: widget.gymMembershipController!,
        ),
      SettingsPage(
        username: widget.session.user,
        onRequestAccountDeletion: widget.onRequestAccountDeletion,
        onLogout: widget.onLogout,
        onOpenPushPreferences: widget.onOpenPushPreferences,
        onOpenPasswordChange: widget.onOpenPasswordChange,
      ),
    ];
    final planIndex = pages.length;

    return Scaffold(
      body: IndexedStack(index: _selectedTab, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedTab,
        onTap: (index) {
          if (widget.onOpenPlans != null && index == planIndex) {
            widget.onOpenPlans?.call();
            return;
          }
          setState(() => _selectedTab = index);
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: l10n.homeTabLabel,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_today_rounded),
            label: l10n.calendarTabLabel,
          ),
          if (hasGym)
            BottomNavigationBarItem(
              icon: const Icon(Icons.storefront_rounded),
              label: l10n.myGymTabLabel,
            ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.settingsTabLabel,
          ),
          if (widget.onOpenPlans != null)
            BottomNavigationBarItem(
              icon: const Icon(Icons.workspace_premium_outlined),
              label: l10n.plansTabLabel,
            ),
        ],
      ),
    );
  }
}
