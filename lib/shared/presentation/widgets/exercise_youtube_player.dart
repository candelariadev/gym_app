import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/connectivity/internet_availability_controller.dart';
import '../../../l10n/app_localizations.dart';

String? youtubeVideoId(String rawUrl) {
  final normalized = rawUrl.trim();
  if (RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(normalized)) return normalized;

  final uri = Uri.tryParse(normalized);
  if (uri == null || uri.scheme != 'https') return null;
  final host = uri.host.toLowerCase();
  final segments = uri.pathSegments.where((segment) => segment.isNotEmpty);

  String? candidate;
  if (host == 'youtu.be' || host == 'www.youtu.be') {
    candidate = segments.isEmpty ? null : segments.first;
  } else if (const {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'youtube-nocookie.com',
    'www.youtube-nocookie.com',
  }.contains(host)) {
    candidate = uri.queryParameters['v'];
    if (candidate == null && segments.length >= 2) {
      final prefix = segments.first;
      if (prefix == 'shorts' || prefix == 'embed' || prefix == 'live') {
        candidate = segments.elementAt(1);
      }
    }
  }

  return candidate != null && RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(candidate)
      ? candidate
      : null;
}

String? youtubeThumbnailUrl(String rawUrl) {
  final videoId = youtubeVideoId(rawUrl);
  return videoId == null
      ? null
      : 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';
}

class ExerciseYoutubeInlinePlayerCard extends StatefulWidget {
  const ExerciseYoutubeInlinePlayerCard({
    super.key,
    required this.actionKey,
    required this.primaryColor,
    this.youtubeUrl,
    this.fallbackImageUrl,
  });

  final Key actionKey;
  final Color primaryColor;
  final String? youtubeUrl;
  final String? fallbackImageUrl;

  @override
  State<ExerciseYoutubeInlinePlayerCard> createState() =>
      _ExerciseYoutubeInlinePlayerCardState();
}

class _ExerciseYoutubeInlinePlayerCardState
    extends State<ExerciseYoutubeInlinePlayerCard> {
  YoutubePlayerController? _controller;
  String? _activeVideoId;
  bool _offlineResetScheduled = false;

  @override
  void didUpdateWidget(covariant ExerciseYoutubeInlinePlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (youtubeVideoId(oldWidget.youtubeUrl ?? '') !=
        youtubeVideoId(widget.youtubeUrl ?? '')) {
      _resetPlayer();
    }
  }

  @override
  void dispose() {
    _resetPlayer();
    super.dispose();
  }

  void _startPlayer(String videoId) {
    if (_activeVideoId == videoId && _controller != null) return;
    _resetPlayer();
    setState(() {
      _activeVideoId = videoId;
      _controller = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          strictRelatedVideos: true,
          privacyEnhancedMode: true,
          interfaceLanguage: 'es',
        ),
      );
    });
  }

  void _resetPlayer() {
    final controller = _controller;
    _controller = null;
    _activeVideoId = null;
    if (controller != null) unawaited(controller.close());
  }

  @override
  Widget build(BuildContext context) {
    final online = InternetAvailabilityScope.isOnline(context);
    final normalizedVideoUrl = widget.youtubeUrl?.trim() ?? '';
    final videoId = youtubeVideoId(normalizedVideoUrl);
    final canPlay = online && videoId != null;
    final isPlaying =
        canPlay && _controller != null && _activeVideoId == videoId;

    if (!online && _controller != null && !_offlineResetScheduled) {
      _offlineResetScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _offlineResetScheduled = false;
        if (!mounted) return;
        setState(_resetPlayer);
      });
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: isPlaying
            ? YoutubePlayer(
                key: const ValueKey('exercise-inline-youtube-player'),
                controller: _controller!,
                aspectRatio: 16 / 9,
              )
            : _ExerciseVideoPreview(
                actionKey: widget.actionKey,
                primaryColor: widget.primaryColor,
                canPlay: canPlay,
                videoId: videoId,
                fallbackImageUrl: widget.fallbackImageUrl,
                onPlay: canPlay ? () => _startPlayer(videoId) : null,
              ),
      ),
    );
  }
}

class _ExerciseVideoPreview extends StatelessWidget {
  const _ExerciseVideoPreview({
    required this.actionKey,
    required this.primaryColor,
    required this.canPlay,
    required this.videoId,
    required this.fallbackImageUrl,
    required this.onPlay,
  });

  final Key actionKey;
  final Color primaryColor;
  final bool canPlay;
  final String? videoId;
  final String? fallbackImageUrl;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final thumbnailUrl = canPlay && videoId != null
        ? 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg'
        : _resolveHttpImageUrl(fallbackImageUrl);

    return Semantics(
      button: canPlay,
      label: canPlay ? l10n.exerciseVideoPlay : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: actionKey,
          onTap: onPlay,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF8E735D), Color(0xFF56473E)],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (thumbnailUrl != null)
                  Image.network(
                    thumbnailUrl,
                    key: const ValueKey('exercise-video-thumbnail'),
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => _mediaFallback(),
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: Colors.black.withValues(alpha: 0.18),
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(),
                      );
                    },
                  ),
                Container(color: Colors.black.withValues(alpha: 0.16)),
                Center(
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: canPlay
                          ? primaryColor.withValues(alpha: 0.92)
                          : Colors.black.withValues(alpha: 0.28),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      canPlay
                          ? Icons.play_arrow_rounded
                          : Icons.fitness_center_rounded,
                      color: Colors.white,
                      size: canPlay ? 48 : 36,
                    ),
                  ),
                ),
                if (canPlay)
                  Positioned(
                    left: AppSpacing.medium,
                    right: AppSpacing.medium,
                    bottom: AppSpacing.small,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.medium,
                          vertical: AppSpacing.xSmall,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.exerciseVideoPlay,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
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
    );
  }

  Widget _mediaFallback() => Container(
    color: Colors.black.withValues(alpha: 0.12),
    alignment: Alignment.center,
    child: const Icon(
      Icons.image_not_supported_outlined,
      size: 42,
      color: Colors.white70,
    ),
  );
}

String? _resolveHttpImageUrl(String? raw) {
  final value = raw?.trim() ?? '';
  return value.startsWith('http://') || value.startsWith('https://')
      ? value
      : null;
}

Future<void> showExerciseYoutubePlayer(
  BuildContext context, {
  required String youtubeUrl,
}) async {
  if (!InternetAvailabilityScope.isOnline(context)) return;
  final videoId = youtubeVideoId(youtubeUrl);
  if (videoId == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).exerciseVideoOpenError),
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ExerciseYoutubePlayerSheet(videoId: videoId),
  );
}

class _ExerciseYoutubePlayerSheet extends StatefulWidget {
  const _ExerciseYoutubePlayerSheet({required this.videoId});

  final String videoId;

  @override
  State<_ExerciseYoutubePlayerSheet> createState() =>
      _ExerciseYoutubePlayerSheetState();
}

class _ExerciseYoutubePlayerSheetState
    extends State<_ExerciseYoutubePlayerSheet> {
  late final YoutubePlayerController _controller;
  bool _closingForOffline = false;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        strictRelatedVideos: true,
        privacyEnhancedMode: true,
        interfaceLanguage: 'es',
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_controller.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final online = InternetAvailabilityScope.isOnline(context);
    if (!online && !_closingForOffline) {
      _closingForOffline = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }

    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.exerciseVideoTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: LayoutBuilder(
              builder: (context, constraints) => YoutubePlayer(
                controller: _controller,
                aspectRatio: constraints.maxWidth < 356 ? 16 / 10 : 16 / 9,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
