import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/advised/presentation/pages/body_measurements_page.dart';
import 'package:gym_app/features/advised/presentation/pages/measurement_summary.dart';
import 'package:gym_app/features/advised/presentation/widgets/body_measurement_gate.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

class _Repository implements BodyMeasurements {
  @override
  Future<bool> enabled() async => true;
  bool atLimit = false;
  BodyEntry? saved;
  int reads = 0;
  @override
  Future<BodyMonth> month(DateTime date) async {
    reads++;
    return (earliest: null, entries: [?saved]);
  }

  @override
  Future<BodyEntry> save(BodyEntry entry) async {
    if (atLimit) throw const BodyMeasurementMonthlyLimit();
    return saved = BodyEntry(
      date: entry.date,
      weightKg: entry.weightKg,
      protocol: entry.protocol,
      age: entry.age,
      folds: entry.folds,
      version: 1,
      fatPercent: 23.5,
    );
  }
}

void main() {
  testWidgets(
    'muestra el acceso a mediciones solo cuando lo habilita el servidor',
    (t) async {
      for (final enabled in [false, true]) {
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BodyMeasurementGate(
                key: ValueKey(enabled),
                enabled: () async => enabled,
                child: const Text('Mediciones corporales'),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(
          find.text('Mediciones corporales'),
          enabled ? findsOneWidget : findsNothing,
        );
      }
    },
  );
  testWidgets('compara extremos cronológicos y solo mediciones compatibles', (
    t,
  ) async {
    BodyEntry entry(
      int day,
      double weight,
      BodyProtocol protocol,
      double estimate,
      Map<String, double> folds,
    ) => BodyEntry(
      date: DateTime(2026, 1, day),
      weightKg: weight,
      protocol: protocol,
      age: 30,
      folds: folds,
      version: 1,
      fatPercent: estimate,
    );
    final first = entry(3, 70, BodyProtocol.women, 22, {
      'THIGH': 20,
      'TRICEPS': 18,
    });
    final middle = entry(8, 85, BodyProtocol.women, 28, {'THIGH': 28});
    final last = entry(18, 72, BodyProtocol.women, 21, {
      'THIGH': 18,
      'SUPRAILIAC': 12,
    });
    Future<void> render(List<BodyEntry> entries) async {
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MeasurementSummary(
              entries: entries,
              onOpen: (_) {},
              onRegister: () {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    await render([middle, first, last]);
    expect(find.text('+2 kg'), findsOneWidget);
    expect(find.text('-1 p. p.'), findsOneWidget);
    expect(find.text('-2 mm'), findsOneWidget);
    expect(find.text('Tríceps'), findsNothing);
    await render([
      first,
      entry(20, 72, BodyProtocol.men, 14, {'THIGH': 18}),
    ]);
    expect(find.text('Grasa estimada'), findsNothing);
  });
  testWidgets(
    'registra pliegues en el día elegido y muestra el porcentaje recibido',
    (t) async {
      final repo = _Repository();
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BodyMeasurementsPage(
            repository: repo,
            initialDate: DateTime(2026, 1, 12),
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(String text) async {
        final f = find.text(text).last;
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pumpAndSettle();
      }

      Future<void> fill(String label, String value) async {
        final field = find.widgetWithText(TextFormField, label);
        await t.ensureVisible(field);
        await t.enterText(field, value);
        await t.pump();
      }

      await tap('Métricas');
      await tap('Registrar medición');
      await fill('Peso (kg)', '68,5');
      await tap('Solo registro');
      await tap('Tres pliegues · mujeres');
      await fill('Edad el día de la medición (años)', '35');
      await fill('Tríceps (mm)', '10,5');
      await fill('Suprailíaco (mm)', '14');
      await tap('Guardar medición');
      expect(repo.saved, isNull);
      await fill('Muslo anterior (mm)', '19');
      repo.atLimit = true;
      await tap('Guardar medición');
      expect(repo.saved, isNull);
      expect(find.textContaining('Se alcanzó el límite'), findsOneWidget);
      repo.atLimit = false;
      await tap('Guardar medición');
      expect(repo.saved?.folds, {
        'TRICEPS': 10.5,
        'SUPRAILIAC': 14.0,
        'THIGH': 19.0,
      });
      expect(repo.saved?.weightKg, 68.5);
      expect(repo.saved?.date, DateTime(2026, 1, 12));
      expect(find.textContaining('Grasa corporal estimada'), findsOneWidget);
      expect(find.text('Registros del mes'), findsOneWidget);
      await t.tap(find.byType(ListTile).first);
      await t.pumpAndSettle();
      expect(find.text('Editar medición'), findsOneWidget);
      expect(repo.reads, 2);
    },
  );
}
