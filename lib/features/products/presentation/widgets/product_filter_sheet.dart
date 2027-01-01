import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_products/gymsas_products.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/product_catalog_controller.dart';
import 'product_price.dart';
import 'product_sheet.dart';

/// Edits a copy of the filters. The catalogue changes when it is confirmed.
class ProductFilterSheet extends StatefulWidget {
  const ProductFilterSheet({super.key, required this.controller});

  final ProductCatalogController controller;

  static Future<void> open(
    BuildContext context,
    ProductCatalogController controller,
  ) async {
    final filter = await showProductSheet<GymProductFilter>(
      context,
      (_) => ProductFilterSheet(controller: controller),
    );
    if (filter != null) controller.apply(filter);
  }

  @override
  State<ProductFilterSheet> createState() => _ProductFilterSheetState();
}

class _ProductFilterSheetState extends State<ProductFilterSheet> {
  late final _catalog = widget.controller.catalog!;
  late var _filter = widget.controller.filter;
  late int? _count = widget.controller.failed || widget.controller.loading
      ? null
      : widget.controller.total;
  Timer? _timer;
  int _version = 0;

  @override
  void initState() {
    super.initState();
    if (_count == null) _recount();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _change(GymProductFilter filter) {
    setState(() => _filter = filter);
    _recount();
  }

  void _recount() {
    final version = ++_version;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 200), () async {
      int? count;
      try {
        count = await widget.controller.count(_filter);
      } on Object {
        // The button stays usable without the number.
      }
      if (mounted && version == _version) setState(() => _count = count);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = _catalog.categories
        .where((item) => item.name == _filter.category)
        .firstOrNull;
    final types = category != null
        ? category.types
        : {for (final item in _catalog.categories) ...item.types}.toList();
    final step = _priceStep(_catalog.maxPriceMinor);
    final stops = (_catalog.maxPriceMinor / step).ceil();
    final selected = _filter.maxPriceMinor;
    return ProductSheet(
      title: l10n.productsFilters,
      footer: _Footer(
        clear: TextButton(
          onPressed: () => _change(
            GymProductFilter(search: widget.controller.filter.search),
          ),
          child: Text(l10n.productsClear),
        ),
        confirm: GymPrimaryButton(
          label: _count == null
              ? l10n.productsShowAny
              : l10n.productsShow(_count!),
          onPressed: () => Navigator.of(context).pop(_filter),
        ),
      ),
      children: [
        if (_catalog.categories.isNotEmpty)
          _Group(
            title: l10n.productsCategory,
            children: [
              GymFilterPill(
                label: l10n.productsAll,
                selected: _filter.category == null,
                onPressed: () => _change(_filter.withCategory(null)),
              ),
              for (final item in _catalog.categories)
                GymFilterPill(
                  label: item.name,
                  selected: item == category,
                  onPressed: () => _change(_filter.withCategory(item)),
                ),
            ],
          ),
        if (types.isNotEmpty)
          _Group(
            title: l10n.productsType,
            children: [
              for (final type in types)
                GymFilterPill(
                  label: type,
                  selected: type == _filter.type,
                  onPressed: () => _change(
                    _filter.withType(type == _filter.type ? null : type),
                  ),
                ),
            ],
          ),
        if (stops > 1) ...[
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                _Heading(l10n.productsMaxPrice),
                Text(
                  selected == null
                      ? l10n.productsNoLimit
                      : productPrice(selected, cents: false),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(
              context,
            ).copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
            child: Slider(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.medium),
              min: 1,
              max: stops.toDouble(),
              divisions: stops - 1,
              value: selected == null
                  ? stops.toDouble()
                  : (selected / step).clamp(1, stops).toDouble(),
              semanticFormatterCallback: (value) => value.round() == stops
                  ? l10n.productsNoLimit
                  : productPrice(value.round() * step, cents: false),
              onChanged: (value) => _change(
                _filter.withMaxPrice(
                  value.round() == stops ? null : value.round() * step,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.medium),
        ],
        _Group(
          title: l10n.productsSort,
          children: [
            for (final (order, label) in [
              (GymProductOrder.recent, l10n.productsSortRecent),
              (GymProductOrder.lowestPrice, l10n.productsSortLowest),
              (GymProductOrder.highestPrice, l10n.productsSortHighest),
            ])
              GymFilterPill(
                label: label,
                selected: order == _filter.order,
                onPressed: () => _change(_filter.withOrder(order)),
              ),
          ],
        ),
      ],
    );
  }

  /// Round amounts that divide the catalogue in at most 40 positions.
  static int _priceStep(int maxMinor) {
    for (var unit = 100; ; unit *= 10) {
      for (final step in [unit, unit * 2, unit * 5]) {
        if (maxMinor <= step * 40) return step;
      }
    }
  }
}

/// Places both actions in one row, or stacked when large text needs the width.
class _Footer extends StatelessWidget {
  const _Footer({required this.clear, required this.confirm});

  final Widget clear;
  final Widget confirm;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final needed = MediaQuery.textScalerOf(context).scale(14) / 14 * 260;
      return bounds.maxWidth < needed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [confirm, clear],
            )
          : Row(
              children: [
                clear,
                const SizedBox(width: AppSpacing.medium),
                Expanded(child: confirm),
              ],
            );
    },
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.large),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(title),
        const SizedBox(height: AppSpacing.small),
        Wrap(
          spacing: AppSpacing.xSmall,
          runSpacing: AppSpacing.xSmall,
          children: children,
        ),
      ],
    ),
  );
}
