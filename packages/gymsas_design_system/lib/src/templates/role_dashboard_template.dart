import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

class RoleDashboardTemplate extends StatelessWidget {
  const RoleDashboardTemplate({
    super.key,
    required this.appTitle,
    required this.logoutTooltip,
    required this.greeting,
    required this.roleLabel,
    required this.headline,
    required this.quickActionsTitle,
    required this.metrics,
    required this.content,
    required this.onLogout,
    this.appBarActions = const [],
    this.onRefresh,
    this.notice,
    this.overview = const [],
    this.accountActions = const [],
    this.logoUrl,
    this.fallbackLogo,
    this.dashboardHeroUrl,
  });

  final String appTitle;
  final String logoutTooltip;
  final String greeting;
  final String roleLabel;
  final String headline;
  final String quickActionsTitle;
  final List<Widget> metrics;
  final List<Widget> content;
  final VoidCallback onLogout;
  final List<Widget> appBarActions;
  final Future<void> Function()? onRefresh;
  final Widget? notice;
  final List<Widget> overview;
  final List<Widget> accountActions;
  final String? logoUrl;
  final ImageProvider? fallbackLogo;
  final String? dashboardHeroUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (logoUrl?.isNotEmpty == true || fallbackLogo != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image(
                  image: logoUrl?.isNotEmpty == true
                      ? NetworkImage(logoUrl!)
                      : fallbackLogo!,
                  width: 36,
                  height: 36,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.fitness_center_rounded),
                ),
              ),
              const SizedBox(width: AppSpacing.small),
            ],
            Flexible(child: Text(appTitle, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: logoutTooltip,
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
          ...appBarActions,
          const SizedBox(width: AppSpacing.small),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: onRefresh ?? () async {},
          notificationPredicate: (_) => onRefresh != null,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (dashboardHeroUrl case final url? when url.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.network(
                            url,
                            width: double.infinity,
                            height: 108,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    Text(
                      roleLabel.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.7,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(greeting, style: theme.textTheme.headlineLarge),
                    const SizedBox(height: 6),
                    Text(headline, style: theme.textTheme.bodyMedium),
                    if (accountActions.isNotEmpty)
                      Wrap(spacing: 8, children: accountActions),
                    const SizedBox(height: AppSpacing.medium),
                    if (notice case final dashboardNotice?) ...[
                      dashboardNotice,
                      const SizedBox(height: AppSpacing.large),
                    ],
                    ...overview,
                    if (metrics.isNotEmpty)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          const gap = AppSpacing.medium;
                          final maxColumns = constraints.maxWidth >= 700
                              ? 3
                              : 2;
                          final columns = metrics.length < maxColumns
                              ? metrics.length
                              : maxColumns;
                          final width =
                              (constraints.maxWidth - gap * (columns - 1)) /
                              columns;
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final metric in metrics)
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: width,
                                    maxWidth: width,
                                  ),
                                  child: metric,
                                ),
                            ],
                          );
                        },
                      ),
                    const SizedBox(height: AppSpacing.large),
                    Text(
                      quickActionsTitle,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    ...content,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
