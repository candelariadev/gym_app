import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/settings/presentation/settings_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'account deletion requires confirmation and shows the reference',
    (tester) async {
      var requests = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsPage(
            onLogout: () {},
            onRequestAccountDeletion: () async {
              requests++;
              return 'reference-123';
            },
          ),
        ),
      );

      await tester.tap(find.text('Delete my account'));
      await tester.pumpAndSettle();
      expect(requests, 0);

      await tester.tap(find.text('Request deletion'));
      await tester.pumpAndSettle();
      expect(requests, 1);
      expect(
        find.text('Request received. Reference: reference-123.'),
        findsOneWidget,
      );
    },
  );
}
