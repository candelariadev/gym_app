import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app/app_dependencies.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Android prepara el acceso sin esperar a plugins de identidad',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      // No Firebase or Google platform channels are registered in this test.
      final dependencies = await AppDependencies.production();
      addTearDown(dependencies.dispose);
      final restore = dependencies.sessionController.restore();
      expect(dependencies.sessionController.restore(), same(restore));
      await restore;
      expect(dependencies.signInWithGoogleUseCase, isNotNull);
      expect(dependencies.signInWithEmailUseCase, isNull);
    },
  );
}
