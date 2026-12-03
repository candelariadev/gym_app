import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/branding/tenant_branding_controller.dart';
import 'package:gym_app/features/workout/domain/workout_share_summary.dart';
import 'package:gym_app/features/workout/presentation/pages/workout_wallpaper_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

void main() {
  testWidgets(
    'descargar y compartir reutilizan el PNG y consumen una sola generación',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const channel = MethodChannel('gymsas/workout_wallpaper');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final first = Completer<Uint8List>();
      final second = Completer<Uint8List>();
      messenger.setMockMethodCallHandler(channel, (call) async {
        final bytes = (call.arguments as Map)['png'] as Uint8List;
        switch (call.method) {
          case 'save':
            first.complete(bytes);
          case 'share':
            second.complete(bytes);
        }
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final access = _QuotaAccess();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: WorkoutWallpaperPage(
            sessionId: 'completed-session',
            access: access,
            branding: TenantBranding.defaults,
            summary: WorkoutShareSummary(
              routineName: 'Rutina de fuerza',
              completedAt: DateTime(2026, 12, 1, 18),
              duration: const Duration(minutes: 37),
              exercises: const [
                WorkoutShareExercise(
                  name: 'Sentadilla',
                  sets: 3,
                  repetitions: 24,
                  loadVolumeKg: 1440,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('1 de 1 generaciones disponibles este mes'),
        findsOneWidget,
      );
      expect(find.text('by Gymzas'), findsOneWidget);
      expect(find.text('37 min'), findsOneWidget);
      expect(find.text('Descargar imagen'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final png = await tester.runAsync(() async {
        await tester.tap(find.text('Descargar imagen'));
        for (var frame = 0; frame < 120 && !first.isCompleted; frame++) {
          await Future<void>.delayed(const Duration(milliseconds: 16));
          await tester.pump();
        }
        expect(
          find.text('No se pudo exportar la imagen. Intenta de nuevo.'),
          findsNothing,
        );
        return first.future.timeout(const Duration(seconds: 1));
      });
      expect(png, isNotNull);
      expect(png!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      final header = ByteData.sublistView(png);
      expect(header.getUint32(16), 1080);
      expect(header.getUint32(20), 1920);

      await tester.pump();
      await tester.tap(find.text('Compartir'));
      await tester.pump();
      expect(await second.future, png);
      expect(access.authorizations, ['completed-session']);
      expect(
        find.text('0 de 1 generaciones disponibles este mes'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'una cuota agotada mantiene la vista previa y bloquea nuevas exportaciones',
    (tester) async {
      final access = _QuotaAccess(exhausted: true);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: WorkoutWallpaperPage(
            sessionId: 'another-session',
            branding: TenantBranding.defaults,
            access: access,
            summary: WorkoutShareSummary(
              routineName: 'Rutina terminada',
              completedAt: DateTime(2026, 12, 1),
              duration: const Duration(minutes: 15),
              exercises: const [],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Se agotaron las generaciones de este mes.'),
        findsOneWidget,
      );
      expect(find.text('by Gymzas'), findsOneWidget);
      final download = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Descargar imagen'),
      );
      final share = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Compartir'),
      );
      expect(download.onPressed, isNull);
      expect(share.onPressed, isNull);
      expect(access.authorizations, isEmpty);
    },
  );
}

class _QuotaAccess implements WorkoutWallpaperAccess {
  _QuotaAccess({this.exhausted = false});
  final bool exhausted;
  final authorizations = <String>[];
  final resetsAt = DateTime.now().add(const Duration(days: 1));

  @override
  Future<WorkoutWallpaperQuota> status(String sessionId) async =>
      WorkoutWallpaperQuota(
        limit: 1,
        used: exhausted ? 1 : 0,
        remaining: exhausted ? 0 : 1,
        resetsAt: resetsAt,
        authorized: false,
      );

  @override
  Future<WorkoutWallpaperQuota> authorize(String sessionId) async {
    authorizations.add(sessionId);
    return WorkoutWallpaperQuota(
      limit: 1,
      used: 1,
      remaining: 0,
      resetsAt: resetsAt,
      authorized: true,
    );
  }
}
