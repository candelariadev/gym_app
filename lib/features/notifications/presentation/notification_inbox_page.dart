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

  Future<void> _markRead(Set<String> ids) async {
    try {
      final items = await widget.repository.markInboxRead(ids);
      if (mounted) setState(() => _items = items);
    } on NotificationException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).notificationErrorStorage,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final monday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday + 1,
    );
    final groups = <String, List<ReceivedNotification>>{};
    for (final item in _items) {
      final day = DateUtils.dateOnly(item.createdAt.toLocal());
      final label = day == today
          ? l10n.inboxToday
          : day.isBefore(monday)
          ? l10n.inboxEarlier
          : l10n.inboxThisWeek;
      (groups[label] ??= []).add(item);
    }
    final unread = {
      for (final item in _items)
        if (!item.isRead) item.id,
    };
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
                    if (_items.isNotEmpty) ...[
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.inboxUnread(unread.length),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          if (unread.isNotEmpty)
                            TextButton(
                              onPressed: () => _markRead(unread),
                              child: Text(l10n.inboxMarkAll),
                            ),
                        ],
                      ),
                      for (final group in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 8),
                          child: Text(
                            group.key,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        for (final item in group.value)
                          _NotificationTile(
                            key: ValueKey(item.id),
                            item: item,
                            onOpenRoutine: widget.onOpenRoutine,
                            onRead: () => _markRead({item.id}),
                          ),
                      ],
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    super.key,
    required this.item,
    required this.onRead,
    this.onOpenRoutine,
  });
  final VoidCallback onRead;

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
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          vertical: AppSpacing.small,
          horizontal: AppSpacing.medium,
        ),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Icon(
            item.type == 'routine_ready'
                ? Icons.fitness_center_rounded
                : Icons.campaign_outlined,
          ),
        ),
        title: Text(
          item.title,
          style: TextStyle(
            fontWeight: item.isRead ? FontWeight.w500 : FontWeight.w800,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.body),
            const SizedBox(height: AppSpacing.xSmall),
            Text('$date · $time', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        trailing: open == null ? null : const Icon(Icons.chevron_right_rounded),
        onTap: open == null && item.isRead
            ? null
            : () {
                if (!item.isRead) onRead();
                if (open != null) {
                  open(
                    PushRoutineReference(
                      routineId: routineId!,
                      notificationId: item.id,
                    ),
                  );
                }
              },
      ),
    );
  }
}
