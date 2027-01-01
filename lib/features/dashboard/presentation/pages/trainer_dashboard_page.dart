import '../../../advised/presentation/widgets/body_measurement_gate.dart';
import 'package:flutter/material.dart';
import 'package:gymsas_auth/gymsas_auth.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_dashboard/gymsas_dashboard.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/localization/auth_localizations.dart';
import '../../../membership/presentation/pages/my_gym_page.dart';
import '../../../settings/presentation/settings_page.dart';
import '../../../../core/branding/tenant_branding_controller.dart';

class TrainerDashboardPage extends StatefulWidget {
  const TrainerDashboardPage({
    super.key,
    required this.session,
    required this.branding,
    required this.getTrainerDashboard,
    required this.onLogout,
    required this.onOpenClients,
    required this.onCreateRoutine,
    required this.onOpenExerciseCatalog,
    this.onOpenInbox,
    this.onBodyCalendar,
    this.bodyMeasurementsEnabled,
    this.onOpenPushPreferences,
    this.onRequestAccountDeletion,
  });

  final AuthSession session;
  final TenantBranding branding;
  final GetTrainerDashboardUseCase getTrainerDashboard;
  final VoidCallback onLogout;
  final VoidCallback onOpenClients;
  final VoidCallback onCreateRoutine;
  final VoidCallback onOpenExerciseCatalog;
  final VoidCallback? onOpenInbox;
  final VoidCallback? onBodyCalendar;
  final Future<bool> Function()? bodyMeasurementsEnabled;
  final VoidCallback? onOpenPushPreferences;
  final Future<String> Function()? onRequestAccountDeletion;

  @override
  State<TrainerDashboardPage> createState() => _TrainerDashboardPageState();
}

class _TrainerDashboardPageState extends State<TrainerDashboardPage> {
  late Future<TrainerDashboard> _dashboard;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _dashboard = widget.getTrainerDashboard();
  }

  Future<void> _refreshDashboard() async {
    final next = widget.getTrainerDashboard();
    setState(() {
      _dashboard = next;
    });
    await next;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final home = FutureBuilder<TrainerDashboard>(
      future: _dashboard,
      builder: (context, snapshot) {
        final dashboard = snapshot.data;
        return RoleDashboardTemplate(
          appTitle: widget.branding.brandName,
          logoUrl: widget.branding.assets.logoUrl,
          fallbackLogo: const AssetImage('web/icons/Icon-192.png'),
          dashboardHeroUrl: widget.branding.assets.dashboardHeroUrl,
          logoutTooltip: l10n.logoutTooltip,
          greeting: widget.session.nickname?.trim().isNotEmpty == true
              ? l10n.greeting(widget.session.nickname!.trim())
              : l10n.homeTabLabel,
          roleLabel: l10n.roleLabel(widget.session.role),
          headline: l10n.trainerHeadline,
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
          onRefresh: _refreshDashboard,
          metrics: [
            MetricCard(
              label: l10n.trainerActiveClients,
              value: _metricValue(dashboard?.activeClients, l10n),
              icon: Icons.groups_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            MetricCard(
              label: l10n.trainerAssignedWorkouts,
              value: _metricValue(dashboard?.assignedWorkouts, l10n),
              icon: Icons.fitness_center_rounded,
              color: Theme.of(context).colorScheme.tertiary,
            ),
          ],
          content: [
            if (widget.onBodyCalendar != null &&
                widget.bodyMeasurementsEnabled != null)
              BodyMeasurementGate(
                enabled: widget.bodyMeasurementsEnabled!,
                child: DashboardActionTile(
                  title: l10n.bodyTitle,
                  subtitle: l10n.bodyDescription,
                  icon: Icons.monitor_weight_outlined,
                  onTap: widget.onBodyCalendar!,
                ),
              ),
            DashboardActionTile(
              title: l10n.trainerClientsAction,
              subtitle: l10n.trainerClientsActionDescription,
              icon: Icons.people_alt_outlined,
              onTap: widget.onOpenClients,
            ),
            DashboardActionTile(
              title: l10n.trainerCreateWorkoutAction,
              subtitle: l10n.trainerCreateWorkoutActionDescription,
              icon: Icons.add_task_rounded,
              onTap: widget.onCreateRoutine,
            ),
            DashboardActionTile(
              title: l10n.exerciseCatalogAction,
              subtitle: l10n.exerciseCatalogActionDescription,
              icon: Icons.menu_book_rounded,
              onTap: widget.onOpenExerciseCatalog,
            ),
          ],
        );
      },
    );
    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: [
          home,
          SettingsPage(
            roleLabel: l10n.roleLabel(widget.session.role),
            plan: widget.session.plan,
            onOpenGym: widget.session.isIndividualAccount
                ? null
                : () => MyGymPage.open(context),
            nickname: widget.session.nickname,
            onRequestAccountDeletion: widget.onRequestAccountDeletion,
            onLogout: widget.onLogout,
            onOpenPushPreferences: widget.onOpenPushPreferences,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedTab,
        onTap: (index) => setState(() => _selectedTab = index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: l10n.homeTabLabel,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.settingsTabLabel,
          ),
        ],
      ),
    );
  }

  String _metricValue(DashboardMetric? metric, AppLocalizations l10n) {
    if (metric == null || !metric.isAvailable || metric.value == null) {
      return l10n.metricUnavailable;
    }
    return metric.value.toString();
  }
}
