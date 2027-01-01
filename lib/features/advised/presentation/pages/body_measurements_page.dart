import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/app_localizations.dart';
import 'measurement_summary.dart';

class BodyMeasurementsPage extends StatefulWidget {
  const BodyMeasurementsPage({
    super.key,
    required this.repository,
    this.initialDate,
  });
  final BodyMeasurements repository;
  final DateTime? initialDate;
  static const routeName = '/personal/body-measurements';
  @override
  State<BodyMeasurementsPage> createState() => _BodyMeasurementsPageState();
}

class _BodyMeasurementsPageState extends State<BodyMeasurementsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _openMetrics(DateTime date) {
    _select(date);
    _tabs.animateTo(1);
  }

  late DateTime _date = DateUtils.dateOnly(
    widget.initialDate ?? DateTime.now(),
  );
  late Future<BodyMonth> _request = widget.repository.month(_date);

  void _select(DateTime date) {
    setState(() {
      if (!DateUtils.isSameMonth(date, _date)) {
        _request = widget.repository.month(date);
      }
      _date = date;
    });
  }

  void _reload() {
    setState(() {
      _request = widget.repository.month(_date);
    });
  }

  Future<void> _edit(BodyEntry? entry) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _MeasurementForm(
          repository: widget.repository,
          date: _date,
          existing: entry,
        ),
      ),
    );
    if (changed != null && mounted) {
      if (changed) _tabs.animateTo(0);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final number = NumberFormat('0.#', locale);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.bodyTitle),
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l.bodySummaryTab),
            Tab(text: l.bodyMetricsTab),
          ],
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<BodyMonth>(
          future: _request,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(child: GymLoadingStatus(label: l.loadingData));
            }
            if (!snapshot.hasData) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.bodyLoadError),
                    TextButton(
                      onPressed: _reload,
                      child: Text(l.trainingRetryMethods),
                    ),
                  ],
                ),
              );
            }
            final month = snapshot.requireData;
            final entry = month.entries
                .where((e) => DateUtils.isSameDay(e.date, _date))
                .firstOrNull;
            final first = month.earliest ?? DateTime(1);
            return Column(
              children: [
                _MonthNavigation(date: _date, first: first, onDay: _select),
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      MeasurementSummary(
                        entries: month.entries,
                        onOpen: _openMetrics,
                        onRegister: () => _tabs.animateTo(1),
                      ),
                      ListView(
                        padding: const EdgeInsets.all(AppSpacing.medium),
                        children: [
                          GymSurface(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Material(
                                  type: MaterialType.transparency,
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(
                                      Icons.calendar_month_outlined,
                                    ),
                                    title: Text(
                                      DateFormat.yMMMMd(locale).format(_date),
                                    ),
                                    trailing: const Icon(
                                      Icons.edit_calendar_outlined,
                                    ),
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: _date.isBefore(first)
                                            ? first
                                            : _date,
                                        firstDate: first,
                                        lastDate: DateUtils.dateOnly(
                                          DateTime.now(),
                                        ),
                                      );
                                      if (date != null && mounted) {
                                        _select(date);
                                      }
                                    },
                                  ),
                                ),
                                if (entry == null)
                                  Text(l.bodyEmptyDay)
                                else ...[
                                  Text(
                                    l.bodyWeightValue(
                                      number.format(entry.weightKg),
                                    ),
                                    style: theme.textTheme.headlineMedium,
                                  ),
                                  Text(
                                    entry.fatPercent == null
                                        ? (entry.protocol == BodyProtocol.track
                                              ? l.bodyNoEstimate
                                              : l.bodyOutside)
                                        : l.bodyEstimated(
                                            number.format(entry.fatPercent),
                                          ),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  if (entry.protocol != BodyProtocol.track)
                                    Text(l.bodyMethodNote),
                                  for (final fold in entry.folds.entries)
                                    Text(
                                      l.bodyFoldValue(
                                        l.bodySite(fold.key),
                                        number.format(fold.value),
                                      ),
                                    ),
                                ],
                                const SizedBox(height: AppSpacing.medium),
                                FilledButton.icon(
                                  onPressed: () => _edit(entry),
                                  icon: const Icon(Icons.edit_outlined),
                                  label: Text(
                                    entry == null ? l.bodyAdd : l.bodyEdit,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.large),
                          _MeasurementCalendar(
                            date: _date,
                            first: first,
                            recorded: {
                              for (final item in month.entries) item.date.day,
                            },
                            onDay: _select,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MonthNavigation extends StatelessWidget {
  const _MonthNavigation({
    required this.date,
    required this.first,
    required this.onDay,
  });
  final DateTime date, first;
  final ValueChanged<DateTime> onDay;
  @override
  Widget build(BuildContext context) {
    final local = MaterialLocalizations.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final start = DateTime(date.year, date.month);
    final previous = DateTime(date.year, date.month, 0);
    final next = DateTime(date.year, date.month + 1);
    return Row(
      children: [
        IconButton(
          tooltip: local.previousMonthTooltip,
          icon: const Icon(Icons.chevron_left),
          onPressed: previous.isBefore(first) ? null : () => onDay(previous),
        ),
        Expanded(
          child: Text(
            local.formatMonthYear(start),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: local.nextMonthTooltip,
          icon: const Icon(Icons.chevron_right),
          onPressed: next.isAfter(today) ? null : () => onDay(next),
        ),
      ],
    );
  }
}

class _MeasurementCalendar extends StatelessWidget {
  const _MeasurementCalendar({
    required this.date,
    required this.first,
    required this.recorded,
    required this.onDay,
  });
  final DateTime date, first;
  final Set<int> recorded;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final local = MaterialLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final today = DateUtils.dateOnly(DateTime.now());
    final leading = DateUtils.firstDayOffset(date.year, date.month, local);
    final days = DateUtils.getDaysInMonth(date.year, date.month);
    final firstWeekday = local.firstDayOfWeekIndex;
    final l = AppLocalizations.of(context);
    return Column(
      children: [
        Table(
          children: [
            TableRow(
              children: [
                for (int i = 0; i < 7; i++)
                  Center(
                    child: Text(local.narrowWeekdays[(firstWeekday + i) % 7]),
                  ),
              ],
            ),
            for (int week = 0; week * 7 < leading + days; week++)
              TableRow(
                children: [
                  for (int i = 0; i < 7; i++)
                    Builder(
                      builder: (context) {
                        final day = 1 + week * 7 + i - leading;
                        if (day < 1 || day > days) {
                          return const SizedBox.shrink();
                        }
                        final target = DateTime(date.year, date.month, day);
                        final enabled =
                            !target.isBefore(first) && !target.isAfter(today);
                        final selected = DateUtils.isSameDay(target, date);
                        final hasEntry = recorded.contains(day);
                        final textColor = selected
                            ? colors.onPrimaryContainer
                            : (enabled
                                  ? colors.onSurface
                                  : Theme.of(context).disabledColor);
                        return Semantics(
                          selected: selected,
                          button: true,
                          enabled: enabled,
                          label: [
                            local.formatFullDate(target),
                            if (hasEntry) l.bodyRecorded,
                          ].join(', '),
                          child: ExcludeSemantics(
                            child: InkWell(
                              onTap: enabled ? () => onDay(target) : null,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 44,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? colors.primaryContainer
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      local.formatDecimal(day),
                                      style: TextStyle(color: textColor),
                                    ),
                                    SizedBox(
                                      height: 6,
                                      child: hasEntry
                                          ? Icon(
                                              Icons.circle,
                                              size: 5,
                                              color: textColor,
                                            )
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _MeasurementForm extends StatefulWidget {
  const _MeasurementForm({
    required this.repository,
    required this.date,
    this.existing,
  });
  final BodyMeasurements repository;
  final DateTime date;
  final BodyEntry? existing;
  @override
  State<_MeasurementForm> createState() => _MeasurementFormState();
}

class _MeasurementFormState extends State<_MeasurementForm> {
  final _key = GlobalKey<FormState>();
  late var _protocol = widget.existing?.protocol ?? BodyProtocol.track;
  late final _weight = TextEditingController(
    text: widget.existing?.weightKg.toString() ?? '',
  );
  late final _age = TextEditingController(
    text: widget.existing?.age?.toString() ?? '',
  );
  static const _sites = [
    'CHEST',
    'ABDOMEN',
    'THIGH',
    'TRICEPS',
    'SUPRAILIAC',
    'GLUTEAL',
    'FLANK',
    'ADDUCTOR',
  ];
  late final _folds = {
    for (final site in _sites)
      site: TextEditingController(
        text: widget.existing?.folds[site]?.toString() ?? '',
      ),
  };
  bool _saving = false;
  bool _conflict = false;
  String? _error;

  @override
  void dispose() {
    _weight.dispose();
    _age.dispose();
    for (final c in _folds.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _parse(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
  Widget _field(
    String label,
    TextEditingController c,
    double max, {
    bool required = true,
    bool integer = false,
  }) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.small),
      child: TextFormField(
        controller: c,
        keyboardType: TextInputType.numberWithOptions(decimal: !integer),
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(labelText: label),
        validator: (raw) {
          final text = raw?.trim() ?? '';
          if (!required && text.isEmpty) return null;
          final value = _parse(text);
          if (value == null ||
              !value.isFinite ||
              value <= 0 ||
              value > max ||
              (integer && int.tryParse(text) == null)) {
            return l.bodyInvalid(max.toInt());
          }
          return null;
        },
      ),
    );
  }

  Future<void> _save() async {
    if (_saving || !_key.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository.save(
        BodyEntry(
          date: widget.date,
          weightKg: _parse(_weight.text)!,
          protocol: _protocol,
          age: _protocol == BodyProtocol.track
              ? null
              : int.parse(_age.text.trim()),
          folds: {
            for (final f in _folds.entries)
              if (f.value.text.trim().isNotEmpty) f.key: _parse(f.value.text)!,
          },
          version: widget.existing?.version ?? 0,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on BodyEntryConflict {
      if (mounted) {
        setState(() {
          _saving = false;
          _conflict = true;
          _error = l.bodyConflict;
        });
      }
    } on BodyMeasurementMonthlyLimit {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l.bodyMonthlyLimitReached;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l.bodySaveError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final otherSites = _sites.where((s) => !_protocol.sites.contains(s));
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.existing == null ? l.bodyAdd : l.bodyEdit),
        ),
        body: SafeArea(
          child: Form(
            key: _key,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    MaterialLocalizations.of(
                      context,
                    ).formatFullDate(widget.date),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  _field(l.bodyWeight, _weight, 650),
                  DropdownButtonFormField<BodyProtocol>(
                    initialValue: _protocol,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.bodyProtocol),
                    items: [
                      for (final p in BodyProtocol.values)
                        DropdownMenuItem(
                          value: p,
                          child: Text(l.bodyProtocolName(p.key)),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (p) => setState(() => _protocol = p!),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  if (_protocol != BodyProtocol.track) ...[
                    Text(l.bodyMethodNote),
                    const SizedBox(height: AppSpacing.small),
                    _field(l.bodyAge, _age, 125, integer: true),
                    for (final s in _protocol.sites)
                      _field('${l.bodySite(s)} (mm)', _folds[s]!, 150),
                  ],
                  ExpansionTile(
                    maintainState: true,
                    title: Text(l.bodyOptional),
                    children: [
                      for (final s in otherSites)
                        _field(
                          '${l.bodySite(s)} (mm)',
                          _folds[s]!,
                          150,
                          required: false,
                        ),
                    ],
                  ),
                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.medium),
                  FilledButton(
                    onPressed: _saving
                        ? null
                        : (_conflict
                              ? () => Navigator.of(context).pop(false)
                              : _save),
                    child: Text(_conflict ? l.bodyReload : l.bodySave),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
