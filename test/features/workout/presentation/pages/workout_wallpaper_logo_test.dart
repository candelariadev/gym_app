import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/branding/tenant_branding_controller.dart';
import 'package:gym_app/features/workout/domain/workout_share_summary.dart';
import 'package:gym_app/features/workout/presentation/pages/workout_wallpaper_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

const _logoUrl = 'https://cdn.example/levelup.png';
const _logo = CachedNetworkImageProvider(_logoUrl);
const _platform = MethodChannel('gymsas/workout_wallpaper');
final _android = TargetPlatformVariant.only(TargetPlatform.android);

void main() {
  tearDown(() {
    imageCache.clear();
    imageCache.clearLiveImages();
  });

  testWidgets('muestra el logo del gimnasio al terminar y en la imagen', (
    tester,
  ) async {
    await _seedLogo(tester);
    await tester.pumpWidget(_app(logoUrl: _logoUrl));
    await tester.pumpAndSettle();

    expect(find.image(_logo), findsNWidgets(2));
    expect(find.bySemanticsLabel('Level Up'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(GymWorkoutWallpaper),
        matching: find.image(_logo),
      ),
      findsOneWidget,
    );
    expect(find.text('by Gymzas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('conserva el resumen de un gimnasio sin logo', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Level Up'), findsOneWidget);
    expect(find.image(_logo), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la imagen exportada contiene el logo del gimnasio', (
    tester,
  ) async {
    final exported = _captureExports(tester);
    await _seedLogo(tester);
    await tester.pumpWidget(_app(logoUrl: _logoUrl, access: _Access()));
    await tester.pumpAndSettle();

    await _share(tester, () => exported.isNotEmpty);

    expect(await _hasLogo(tester, exported.single), isTrue);
  }, variant: _android);

  testWidgets('sin red exporta sin logo y lo incluye al reintentar', (
    tester,
  ) async {
    final exported = _captureExports(tester);
    var download = _pendingLogo();
    await tester.pumpWidget(_app(logoUrl: _logoUrl, access: _Access()));
    download.completeError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.image(_logo), findsNothing);

    download = _pendingLogo();
    await _share(
      tester,
      () => exported.length == 1,
      afterTap: () => download.completeError(StateError('offline')),
    );
    expect(await _hasLogo(tester, exported.first), isFalse);

    await _seedLogo(tester);
    await _share(tester, () => exported.length == 2);
    expect(await _hasLogo(tester, exported.last), isTrue);
    expect(tester.takeException(), isNull);
  }, variant: _android);

  testWidgets('la versión sin ejercicios se exporta con los demás datos', (
    tester,
  ) async {
    final exported = _captureExports(tester);
    final access = _Access();
    await _seedLogo(tester);
    await tester.pumpWidget(_app(logoUrl: _logoUrl, access: access));
    await tester.pumpAndSettle();
    expect(find.text('Ejercicio 1'), findsOneWidget);
    await _share(tester, () => exported.length == 1);

    await tester.ensureVisible(find.text('Sin ejercicios'));
    await tester.tap(find.text('Sin ejercicios'));
    await tester.pumpAndSettle();
    expect(find.text('Ejercicio 1'), findsNothing);
    expect(find.text('52 min'), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
    expect(find.text('Level Up'), findsOneWidget);
    expect(find.text('by Gymzas'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _share(tester, () => exported.length == 2);

    final sizes = [
      for (final png in exported)
        (
          ByteData.sublistView(png).getUint32(16),
          ByteData.sublistView(png).getUint32(20),
        ),
    ];
    expect(sizes, [(1080, 1920), (1080, 1080)]);
    // Both images belong to the same workout and use a single generation.
    expect(access.authorizations, 1);
  }, variant: _android);
}

/// Puts a solid magenta logo in the image cache, as if it had been downloaded.
Future<void> _seedLogo(WidgetTester tester) async {
  final image = (await tester.runAsync(() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(const Color(0xFFFF00FF), BlendMode.src);
    return recorder.endRecording().toImage(32, 32);
  }))!;
  imageCache.evict(_logo);
  imageCache.putIfAbsent(
    _logo,
    () => OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: image)),
    ),
  );
}

/// Leaves the logo downloading, so the test decides when it fails.
Completer<ImageInfo> _pendingLogo() {
  imageCache.evict(_logo);
  final download = Completer<ImageInfo>();
  imageCache.putIfAbsent(
    _logo,
    () => OneFrameImageStreamCompleter(download.future),
  );
  return download;
}

List<Uint8List> _captureExports(WidgetTester tester) {
  final exported = <Uint8List>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_platform, (call) async {
    exported.add((call.arguments as Map)['png'] as Uint8List);
    return true;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(_platform, null));
  return exported;
}

Future<void> _share(
  WidgetTester tester,
  bool Function() done, {
  VoidCallback? afterTap,
}) async {
  await tester.tap(find.byIcon(Icons.share_outlined));
  afterTap?.call();
  for (var i = 0; i < 100 && !done(); i++) {
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pumpAndSettle();
  expect(done(), isTrue);
}

Future<bool> _hasLogo(WidgetTester tester, Uint8List png) async =>
    (await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(png);
      final image = (await codec.getNextFrame()).image;
      expect((image.width, image.height), (1080, 1920));
      final pixels = (await image.toByteData())!;
      // Center of the 72 px logo at the header, with a pixel ratio of two.
      final offset = ((112 + 36) * 2 * image.width + (44 + 36) * 2) * 4;
      return pixels.getUint32(offset) == 0xFF00FFFF;
    }))!;

Widget _app({String? logoUrl, WorkoutWallpaperAccess? access}) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppTheme.light(),
  home: WorkoutWallpaperPage(
    justCompleted: true,
    sessionId: 'session-1',
    access: access,
    branding: TenantBranding(
      brandName: 'Level Up',
      palette: TenantBranding.defaults.palette,
      assets: TenantBrandAssets(logoUrl: logoUrl),
    ),
    summary: WorkoutShareSummary(
      routineName: 'Rutina de fuerza para tren superior e inferior',
      completedAt: DateTime(2026, 12, 31, 14),
      duration: const Duration(minutes: 52),
      exercises: [
        for (var i = 1; i <= 7; i++)
          WorkoutShareExercise(
            name: 'Ejercicio $i',
            sets: 3,
            repetitions: 30,
            loadVolumeKg: 600,
          ),
      ],
    ),
  ),
);

class _Access implements WorkoutWallpaperAccess {
  int authorizations = 0;

  WorkoutWallpaperQuota _quota(bool authorized) => WorkoutWallpaperQuota(
    limit: 5,
    used: 1,
    remaining: 4,
    resetsAt: DateTime.now().add(const Duration(days: 1)),
    authorized: authorized,
  );

  @override
  Future<WorkoutWallpaperQuota> status(String sessionId) async => _quota(false);

  @override
  Future<WorkoutWallpaperQuota> authorize(String sessionId) async {
    authorizations++;
    return _quota(true);
  }
}
