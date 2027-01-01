import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/branding/tenant_branding_controller.dart';
import 'package:gym_app/features/products/application/product_availability_controller.dart';
import 'package:gym_app/features/products/presentation/pages/products_page.dart';
import 'package:gym_app/features/products/presentation/widgets/product_filter_sheet.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_products/gymsas_products.dart';

final _image = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

class _Products implements GymProducts {
  bool fails = false;
  final filters = <GymProductFilter>[];
  var all = [
    _product('Proteína de suero', 74900, 'Suplementos', 'Proteína'),
    _product('Toalla', 12900, 'Accesorios', 'Toallas'),
    _product('Guantes', 27900, 'Accesorios', 'Guantes'),
    _product('Llavero', 5000, null, null),
  ];

  static GymProduct _product(
    String name,
    int price,
    String? group,
    String? type,
  ) => GymProduct(
    id: name,
    name: name,
    priceMinor: price,
    category: group,
    type: type,
    image: _image,
  );

  List<GymProduct> _matching(GymProductFilter filter) => all
      .where(
        (item) =>
            item.name.toLowerCase().contains(filter.search.toLowerCase()) &&
            (filter.category == null || filter.category == item.category) &&
            (filter.type == null || filter.type == item.type) &&
            item.priceMinor <= (filter.maxPriceMinor ?? 1 << 31),
      )
      .toList();

  @override
  Future<GymProductCatalog> catalog() async {
    if (fails) throw StateError('offline');
    return GymProductCatalog(
      available: all.isNotEmpty,
      maxPriceMinor: 74900,
      categories: const [
        GymProductCategory('Accesorios', ['Guantes', 'Toallas']),
        GymProductCategory('Suplementos', ['Proteína']),
      ],
    );
  }

  @override
  Future<int> count(GymProductFilter filter) async => _matching(filter).length;

  @override
  Future<GymProductPage> search(GymProductFilter filter, {int page = 0}) async {
    if (fails) throw StateError('offline');
    filters.add(filter);
    final matches = _matching(filter);
    return GymProductPage(
      items: matches.skip(page * 12).take(12).toList(),
      total: matches.length,
      hasNext: matches.length > (page + 1) * 12,
    );
  }
}

Future<void> _open(
  WidgetTester tester,
  _Products products, {
  Size size = const Size(390, 844),
  double textScale = 1,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      theme: theme ?? AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: TenantBrandingScope(
          branding: TenantBranding.fromJson(const {'brandName': 'Norte Fit'}),
          child: child!,
        ),
      ),
      home: ProductsPage(products: products),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('searches, filters by category and recovers from no results', (
    tester,
  ) async {
    await _open(tester, _Products());
    expect(find.text('4 productos'), findsOneWidget);
    expect(find.text(r'$749.00'), findsOneWidget);

    await tester.tap(find.text('Accesorios'));
    await tester.pumpAndSettle();
    expect(find.text('2 productos'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Ningún producto coincide'), findsOneWidget);

    await tester.tap(find.text('Quitar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('4 productos'), findsOneWidget);
    expect(find.text('zzz'), findsNothing);
  });

  testWidgets('applies type and price only after confirming the sheet', (
    tester,
  ) async {
    final products = _Products();
    await _open(tester, products);
    await tester.tap(find.byTooltip('Filtros'));
    await tester.pumpAndSettle();
    final sheet = find.byType(ProductFilterSheet);
    Finder inSheet(String text) =>
        find.descendant(of: sheet, matching: find.text(text));

    await tester.tap(inSheet('Accesorios'));
    await tester.pumpAndSettle();
    expect(inSheet('Proteína'), findsNothing);
    await tester.tap(inSheet('Guantes'));
    tester.widget<Slider>(find.byType(Slider)).onChanged!(14);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 250));
    expect(products.filters, hasLength(1));

    await tester.tap(inSheet('Ver 1 producto'));
    await tester.pumpAndSettle();
    expect(products.filters.last.maxPriceMinor, 28000);
    expect(products.filters.last.type, 'Guantes');
    expect(find.text(r'Hasta $280'), findsOneWidget);
    expect(find.text('1 producto'), findsOneWidget);

    await tester.tap(find.text(r'Hasta $280'));
    await tester.pumpAndSettle();
    expect(products.filters.last.maxPriceMinor, isNull);
  });

  testWidgets('shows the detail with the gym name and no purchase', (
    tester,
  ) async {
    await _open(tester, _Products());
    await tester.tap(find.text('Toalla'));
    await tester.pumpAndSettle();
    expect(find.text('Accesorios, Toallas'), findsOneWidget);
    expect(find.text(r'$129.00 MXN'), findsOneWidget);
    expect(
      find.text('Pregunta por él en la recepción de Norte Fit.'),
      findsOneWidget,
    );
  });

  testWidgets('loads the next page and retries after an error', (tester) async {
    final products = _Products()..fails = true;
    products.all = [
      for (var i = 0; i < 20; i++)
        _Products._product('Artículo $i', 1000, null, null),
    ];
    await _open(tester, products);
    expect(find.textContaining('No se pudieron cargar'), findsOneWidget);

    products.fails = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('20 productos'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Artículo 19'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Artículo 19'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text and the dark theme', (
    tester,
  ) async {
    await _open(
      tester,
      _Products(),
      size: const Size(320, 568),
      textScale: 2,
      theme: AppTheme.dark(),
    );
    await tester.tap(find.byTooltip('Filtros'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('offers products only while the current gym confirms them', () async {
    final products = _Products();
    final controller = ProductAvailabilityController(products);
    await controller.load();
    expect(controller.available, isTrue);
    products.fails = true;
    await controller.load();
    expect(controller.available, isTrue);
    controller.accountChanged();
    expect(controller.available, isFalse);

    products
      ..fails = false
      ..all = [];
    await controller.load();
    expect(controller.available, isFalse);
  });
}
