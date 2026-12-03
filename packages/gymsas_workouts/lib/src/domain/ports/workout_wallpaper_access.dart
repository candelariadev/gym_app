class WorkoutWallpaperQuota {
  const WorkoutWallpaperQuota({
    required this.limit,
    required this.used,
    required this.remaining,
    required this.resetsAt,
    required this.authorized,
  });

  final int limit;
  final int used;
  final int remaining;
  final DateTime resetsAt;
  final bool authorized;
}

abstract interface class WorkoutWallpaperAccess {
  Future<WorkoutWallpaperQuota> status(String sessionId);
  Future<WorkoutWallpaperQuota> authorize(String sessionId);
}
