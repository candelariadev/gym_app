class ExerciseImageUrlResolver {
  const ExerciseImageUrlResolver({
    this.baseUrl = const String.fromEnvironment(
      'GYMSAS_EXERCISE_IMAGE_BASE_URL',
      defaultValue: 'https://gymza-f1837-exercise-media.web.app/v1/',
    ),
  });

  final String baseUrl;

  static final _catalogPath = RegExp(
    r'^/?([A-Za-z0-9_-][A-Za-z0-9_.-]*/[0-9]+)\.(?:jpe?g|webp)$',
    caseSensitive: false,
  );

  String? resolve(String path) {
    final value = path.trim();
    final uri = Uri.tryParse(value);
    if (uri != null && _isHttpUrl(uri)) return uri.toString();

    final match = _catalogPath.firstMatch(value);
    if (match == null) return null;
    final base = Uri.tryParse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/');
    if (base == null ||
        !_isHttpUrl(base) ||
        base.hasQuery ||
        base.hasFragment) {
      return null;
    }
    final key = match.group(1)!;
    return base.resolve('$key.webp').toString();
  }

  List<String> resolveAll(Iterable<String> paths) =>
      List.unmodifiable(paths.map(resolve).whereType<String>().toSet());

  bool _isHttpUrl(Uri uri) =>
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty;
}
