import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';

import '../../../../core/branding/tenant_branding_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/workout_share_summary.dart';
import '../../../advised/presentation/pages/my_progress_page.dart';

enum _WallpaperVersion { full, compact }

class WorkoutWallpaperPage extends StatefulWidget {
  const WorkoutWallpaperPage({
    super.key,
    required this.summary,
    required this.branding,
    required this.sessionId,
    this.access,
    this.justCompleted = false,
  });

  final WorkoutShareSummary summary;
  final TenantBranding branding;
  final String sessionId;
  final WorkoutWallpaperAccess? access;
  final bool justCompleted;

  @override
  State<WorkoutWallpaperPage> createState() => _WorkoutWallpaperPageState();
}

class _WorkoutWallpaperPageState extends State<WorkoutWallpaperPage> {
  static const _logo = AssetImage('web/icons/Icon-192.png');
  static const _platform = MethodChannel('gymsas/workout_wallpaper');
  static const _visibleExercises = 5;
  static const _tenantLogoTimeout = Duration(seconds: 8);

  final _artwork = GlobalKey();
  final _pngs = <_WallpaperVersion, Uint8List>{};
  var _version = _WallpaperVersion.full;
  WorkoutWallpaperQuota? _quota;
  bool _exporting = false;
  bool _loadingQuota = false;
  ImageProvider? _tenantLogo;
  Future<void>? _tenantLogoLoad;

  String? get _tenantLogoUrl {
    final url = widget.branding.assets.logoUrl?.trim();
    return url == null || url.isEmpty ? null : url;
  }

  bool get _canExport =>
      widget.access != null &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  WorkoutWallpaperQuota? get _currentQuota {
    final quota = _quota;
    return quota != null && DateTime.now().isBefore(quota.resetsAt)
        ? quota
        : null;
  }

  bool get _exportDisabled {
    final quota = _currentQuota;
    return _exporting ||
        _loadingQuota ||
        (quota != null && !quota.authorized && quota.remaining == 0);
  }

  @override
  void initState() {
    super.initState();
    if (_canExport) _loadQuota();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureTenantLogo();
  }

  Future<void> _ensureTenantLogo() => _tenantLogoLoad ??= _loadTenantLogo()
      .whenComplete(() => _tenantLogoLoad = null);

  /// Shows the logo only once decoded, so the exported image never captures it
  /// half loaded. A failure leaves the summary usable and is retried on export.
  Future<void> _loadTenantLogo() async {
    final url = _tenantLogoUrl;
    if (url == null || _tenantLogo != null) return;
    final logo = CachedNetworkImageProvider(url);
    var loaded = true;
    await precacheImage(logo, context, onError: (_, _) => loaded = false);
    if (mounted && loaded) setState(() => _tenantLogo = logo);
  }

  Future<void> _loadQuota() async {
    _loadingQuota = true;
    try {
      _quota = await widget.access!.status(widget.sessionId);
    } on WorkoutException {
      _quota = null;
    } finally {
      if (mounted) setState(() => _loadingQuota = false);
    }
  }

  Future<Uint8List> _generatePng() async {
    await _ensureTenantLogo().timeout(_tenantLogoTimeout, onTimeout: () {});
    if (!mounted) throw StateError('Artwork closed');
    await precacheImage(_logo, context);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) throw StateError('Artwork closed');
    final boundary =
        _artwork.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) throw StateError('Could not encode artwork');
      return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
    } finally {
      image.dispose();
    }
  }

  Future<void> _export({required bool save}) async {
    if (_exportDisabled) return;
    setState(() => _exporting = true);
    final l10n = AppLocalizations.of(context);
    try {
      // The selector is locked while exporting, so the preview matches it.
      final png = _pngs[_version] ?? await _generatePng();
      if (!mounted) return;
      // Without the tenant logo, the next export tries to load it again.
      if (_tenantLogoUrl == null || _tenantLogo != null) _pngs[_version] = png;
      if (_currentQuota?.authorized != true) {
        final quota = await widget.access!.authorize(widget.sessionId);
        if (!mounted) return;
        setState(() => _quota = quota);
        if (!quota.authorized) {
          _message(l10n.workoutWallpaperQuotaExhausted);
          return;
        }
      }
      final exported = await _platform.invokeMethod<bool>(
        save ? 'save' : 'share',
        {'png': png},
      );
      if (mounted && save && exported == true) {
        _message(l10n.workoutWallpaperSaved);
      }
    } on WorkoutException catch (error) {
      if (mounted) {
        _message(switch (error.code) {
          WorkoutErrorCode.conflict => l10n.workoutWallpaperSyncRequired,
          WorkoutErrorCode.network ||
          WorkoutErrorCode.timeout => l10n.workoutWallpaperQuotaUnavailable,
          _ => l10n.workoutWallpaperExportError,
        });
      }
    } on Object {
      if (mounted) _message(l10n.workoutWallpaperExportError);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _message(String label) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(label)));

  Widget _quotaDetails(BuildContext context, AppLocalizations l10n) {
    final quota = _currentQuota;
    if (_loadingQuota || _exporting) return const LinearProgressIndicator();
    final label = quota == null
        ? l10n.workoutWallpaperQuotaUnavailable
        : quota.remaining == 0 && !quota.authorized
        ? l10n.workoutWallpaperQuotaExhausted
        : l10n.workoutWallpaperQuotaRemaining(quota.remaining, quota.limit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        if (quota != null)
          Text(
            l10n.workoutWallpaperQuotaResets(
              DateFormat.yMMMd(
                l10n.localeName,
              ).add_jm().format(quota.resetsAt.toLocal()),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final l10n = AppLocalizations.of(context);
    final branding = widget.branding;
    final date = summary.completedAt.toLocal();
    final formatter = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 1;
    final remaining = summary.exercises.length - _visibleExercises;
    final duration = summary.duration;
    final elapsed = duration.inHours > 0
        ? l10n.workoutWallpaperHoursMinutes(
            duration.inHours,
            duration.inMinutes % 60,
          )
        : duration.inMinutes > 0
        ? l10n.workoutWallpaperMinutes(duration.inMinutes)
        : l10n.workoutWallpaperSeconds(duration.inSeconds);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.workoutWallpaperTitle)),
      bottomNavigationBar: _canExport
          ? SafeArea(
              minimum: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
                vertical: AppSpacing.small,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _exportDisabled
                          ? null
                          : () => _export(save: true),
                      icon: const Icon(Icons.download_rounded),
                      label: Text(
                        l10n.workoutWallpaperDownload,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _exportDisabled
                          ? null
                          : () => _export(save: false),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(
                        l10n.workoutWallpaperShare,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
      body: SafeArea(
        bottom: !_canExport,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.justCompleted) ...[
                    GymSurface(
                      child: Column(
                        children: [
                          if (_tenantLogo case final logo?) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image(
                                image: logo,
                                width: 80,
                                height: 80,
                                fit: BoxFit.contain,
                                semanticLabel: branding.brandName,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          Icon(
                            Icons.check_circle_rounded,
                            size: 40,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.workoutWallpaperCompleted,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${l10n.progressSets}: ${summary.completedSets} · $elapsed',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: () => Navigator.of(
                              context,
                            ).pushReplacementNamed(MyProgressPage.routeName),
                            icon: const Icon(Icons.insights),
                            label: Text(l10n.myProgressAction),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(
                              context,
                            ).popUntil((route) => route.isFirst),
                            child: Text(l10n.homeTabLabel),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.medium),
                  ],
                  if (_canExport) ...[
                    _quotaDetails(context, l10n),
                    const SizedBox(height: AppSpacing.small),
                  ],
                  SegmentedButton<_WallpaperVersion>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: _WallpaperVersion.full,
                        label: Text(l10n.workoutWallpaperFull),
                      ),
                      ButtonSegment(
                        value: _WallpaperVersion.compact,
                        label: Text(l10n.workoutWallpaperCompact),
                      ),
                    ],
                    selected: {_version},
                    onSelectionChanged: _exporting
                        ? null
                        : (selected) =>
                              setState(() => _version = selected.single),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: FittedBox(
                      child: RepaintBoundary(
                        key: _artwork,
                        child: MediaQuery.withNoTextScaling(
                          child: GymWorkoutWallpaper(
                            company: branding.brandName,
                            companyLogo: _tenantLogo,
                            compact: _version == _WallpaperVersion.compact,
                            completionLabel: l10n.workoutWallpaperCompleted,
                            routine: summary.routineName.trim().isEmpty
                                ? l10n.todayRoutineTitle
                                : summary.routineName,
                            date: DateFormat.yMMMMd(
                              l10n.localeName,
                            ).format(date),
                            brandColor: branding.toAppColors().primary,
                            logo: _logo,
                            signature: 'by Gymzas',
                            metrics: [
                              (
                                label: l10n.sessionDurationLabel,
                                value: elapsed,
                              ),
                              (
                                label: l10n.workoutWallpaperSetsLabel,
                                value: formatter.format(summary.completedSets),
                              ),
                              if (summary.loadVolumeKg > 0)
                                (
                                  label: l10n.workoutWallpaperVolume,
                                  value:
                                      '${formatter.format(summary.loadVolumeKg)} kg',
                                )
                              else
                                (
                                  label: l10n.workoutWallpaperReps,
                                  value: formatter.format(summary.repetitions),
                                ),
                            ],
                            exerciseLabel: l10n.exercisesLabel,
                            exercises: [
                              for (final exercise in summary.exercises.take(
                                _visibleExercises,
                              ))
                                (
                                  name: exercise.name,
                                  result: l10n.workoutWallpaperSets(
                                    exercise.sets,
                                  ),
                                ),
                            ],
                            remainingExercises: remaining > 0
                                ? l10n.workoutWallpaperMoreExercises(remaining)
                                : null,
                          ),
                        ),
                      ),
                    ),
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
