import 'package:flutter/material.dart';

/// A fixed canvas that exports at 1080 × 1920 with a pixel ratio of two, or at
/// 1080 × 1080 without the exercise list when [compact].
class GymWorkoutWallpaper extends StatelessWidget {
  const GymWorkoutWallpaper({
    super.key,
    required this.company,
    required this.completionLabel,
    required this.routine,
    required this.date,
    required this.metrics,
    required this.exerciseLabel,
    required this.exercises,
    required this.logo,
    required this.signature,
    required this.brandColor,
    this.companyLogo,
    this.compact = false,
    this.remainingExercises,
  });

  static const width = 540.0;
  static const height = 960.0;
  static const compactHeight = 540.0;

  final String company;
  final String completionLabel;
  final String routine;
  final String date;
  final List<({String label, String value})> metrics;
  final String exerciseLabel;
  final List<({String name, String result})> exercises;
  final ImageProvider logo;
  final String signature;
  final Color brandColor;

  /// Decoded before capture by the caller. Without it the header uses an accent.
  final ImageProvider? companyLogo;
  final String? remainingExercises;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const base = Color(0xFF101218);
    const ink = Color(0xFFF7F8FC);
    const muted = Color(0xFFB4B9CB);
    final accent = Color.lerp(brandColor, Colors.white, .55)!;
    final line = accent.withValues(alpha: .23);
    return SizedBox(
      width: width,
      height: compact ? compactHeight : height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color.lerp(base, brandColor, .30)!, base, base],
            stops: const [0, .6, 1],
          ),
        ),
        child: Padding(
          padding: compact
              ? const EdgeInsets.fromLTRB(44, 52, 44, 44)
              : const EdgeInsets.fromLTRB(44, 112, 44, 100),
          child: DefaultTextStyle(
            style: const TextStyle(color: ink, height: 1.08, fontSize: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (companyLogo case final companyLogo?) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image(
                          image: companyLogo,
                          width: 72,
                          height: 72,
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ] else ...[
                      Container(width: 22, height: 4, color: accent),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        company,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                Text(
                  completionLabel.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.8,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  routine,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 56,
                    height: .98,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(date, style: const TextStyle(color: muted, fontSize: 18)),
                const SizedBox(height: 28),
                Row(
                  children: [
                    for (var i = 0; i < metrics.length; i++) ...[
                      if (i > 0) const SizedBox(width: 9),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .045),
                            border: Border.all(color: line),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 15, 12, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  metrics[i].label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 31,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      metrics[i].value,
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (!compact && exercises.isNotEmpty) ...[
                  const SizedBox(height: 30),
                  Text(
                    exerciseLabel,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final exercise in exercises)
                    Container(
                      height: 38,
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: line)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              exercise.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            exercise.result,
                            style: const TextStyle(color: muted, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  if (remainingExercises case final more?) ...[
                    const SizedBox(height: 10),
                    Text(
                      more,
                      style: const TextStyle(color: muted, fontSize: 15),
                    ),
                  ],
                ],
                const Spacer(),
                Divider(height: 1, color: line),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Image(image: logo, width: 34, height: 34),
                    const SizedBox(width: 9),
                    Text(
                      signature,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
