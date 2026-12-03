import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_notifications/gymsas_notifications.dart';

import '../../../l10n/app_localizations.dart';

class NotificationInboxPage extends StatefulWidget {
  const NotificationInboxPage({
    super.key,
    required this.repository,
    this.onOpenRoutine,
  });

  static const routeName = '/notifications/inbox';
  final NotificationsRepository repository;
  final ValueChanged<PushRoutineReference>? onOpenRoutine;

  @override
  State<NotificationInboxPage> createState() => _NotificationInboxPageState();
}

class _NotificationInboxPageState extends State<NotificationInboxPage> {
  List<ReceivedNotification> _items = const [];
  bool _loading = true;
  bool _refreshing = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load(showCache: true);
  }

  Future<void> _load({bool showCache = false}) async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      if (showCache) await _readCache();
      if (!mounted) return;
      final items = await widget.repository.refreshInbox();
      if (mounted) {
        setState(() {
          _items = items;
          _failed = false;
        });
      }
    } on NotificationException {
      if (mounted) setState(() => _failed = true);
    } finally {
      _refreshing = false;
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _readCache() async {
    try {
      final cached = await widget.repository.cachedInbox();
      if (mounted && cached.isNotEmpty) {
        setState(() {
          _items = cached;
          _loading = false;
        });
      }
    } on NotificationException {
      // La bandeja aún puede consultarse si la copia local falla.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: SafeArea(
        child: _loading
            ? Center(child: GymLoadingStatus(label: l10n.loadingData))
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.medium),
                  children: [
                    if (_failed)
                      ListTile(
                        title: Text(l10n.notificationInboxUnavailable),
                        trailing: IconButton(
                          tooltip: l10n.notificationInboxRefresh,
                          icon: const Icon(Icons.refresh_rounded),
                          onPressed: _load,
                        ),
                      )
                    else if (_items.isEmpty)
                      GymSurface(child: Text(l10n.notificationInboxEmpty)),
                    for (final item in _items)
                      _NotificationTile(
                        key: ValueKey(item.id),
                        item: item,
                        onOpenRoutine: widget.onOpenRoutine,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({super.key, required this.item, this.onOpenRoutine});

  final ReceivedNotification item;
  final ValueChanged<PushRoutineReference>? onOpenRoutine;

  @override
  Widget build(BuildContext context) {
    final format = MaterialLocalizations.of(context);
    final localDate = item.createdAt.toLocal();
    final date = format.formatCompactDate(localDate);
    final time = format.formatTimeOfDay(TimeOfDay.fromDateTime(localDate));
    final routineId = item.routineId;
    final open = item.type == 'routine_ready' && routineId != null
        ? onOpenRoutine
        : null;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      leading: Icon(
        item.type == 'routine_ready'
            ? Icons.fitness_center_rounded
            : Icons.campaign_outlined,
      ),
      title: Text(item.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.body),
          const SizedBox(height: AppSpacing.xSmall),
          Text('$date · $time', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      trailing: open == null ? null : const Icon(Icons.chevron_right_rounded),
      onTap: open == null
          ? null
          : () => open(
              PushRoutineReference(
                routineId: routineId!,
                notificationId: item.id,
              ),
            ),
    );
  }
}
