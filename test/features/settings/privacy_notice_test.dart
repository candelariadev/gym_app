import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gym_app/shared/infrastructure/privacy_notice_source.dart';
import 'package:gym_app/shared/presentation/pages/privacy_notice_page.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('muestra el aviso incluido cuando GCP devuelve 404', (
    tester,
  ) async {
    final client = MockClient((request) async {
      expect(request.url, Uri.https('gymzas.com', '/privacy.html'));
      return http.Response('', 404);
    });
    addTearDown(client.close);
    await tester.pumpWidget(_notice(client));
    await tester.pumpAndSettle();

    expect(find.text('Aviso de privacidad de Gymzas'), findsOneWidget);
    expect(find.text('Responsable de tus datos'), findsOneWidget);
    expect(find.textContaining('<h1>'), findsNothing);
  });

  testWidgets('renderiza como contenido el HTML publicado', (tester) async {
    final client = MockClient(
      (_) async => http.Response.bytes(
        utf8.encode(
          '<main><h1>Aviso actualizado de Gymzas</h1>'
          '<p>Esta versión viene del sitio.</p></main>',
        ),
        200,
        headers: {'content-type': 'text/html; charset=utf-8'},
      ),
    );
    addTearDown(client.close);
    await tester.pumpWidget(_notice(client));
    await tester.pumpAndSettle();

    expect(find.text('Aviso actualizado de Gymzas'), findsOneWidget);
    expect(find.text('Esta versión viene del sitio.'), findsOneWidget);
    expect(find.textContaining('<main>'), findsNothing);
  });
}

Widget _notice(http.Client client) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: PrivacyNoticePage(
    loadPublished: (uri) => loadPublishedPrivacyNotice(uri, client: client),
  ),
);
