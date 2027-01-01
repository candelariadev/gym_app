import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_products/gymsas_products.dart';

import '../../../../l10n/app_localizations.dart';
import '../../application/product_catalog_controller.dart';
import '../widgets/product_detail_sheet.dart';
import '../widgets/product_filter_sheet.dart';
import '../widgets/product_photo.dart';
import '../widgets/product_price.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.products});

  static const routeName = '/advised/products';

  final GymProducts products;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  late final _controller = ProductCatalogController(widget.products)..load();
  final _search = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _search.dispose();
    super.dispose();
  }

  void _removeFilters() {
    _search.clear();
    _controller.apply(const GymProductFilter());
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical &&
        notification.metrics.extentAfter < 600) {
      _controller.loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xSmall),
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                label: Text(l10n.homeTabLabel),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => RefreshIndicator(
                  onRefresh: _controller.load,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: CustomScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.large,
                            AppSpacing.xSmall,
                            AppSpacing.large,
                            AppSpacing.small,
                          ),
                          sliver: SliverList.list(
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  l10n.productsTitle,
                                  style: theme.textTheme.headlineLarge,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.medium),
                              _SearchBar(
                                controller: _controller,
                                text: _search,
                              ),
                            ],
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: _Categories(controller: _controller),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.large,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: _ActiveFilters(controller: _controller),
                          ),
                        ),
                        ..._results(context, l10n),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _results(BuildContext context, AppLocalizations l10n) {
    final items = _controller.items;
    if (_controller.failed) {
      return [
        _Message(
          title: l10n.productsLoadError,
          action: l10n.productsRetry,
          onPressed: _controller.load,
        ),
      ];
    }
    if (items.isEmpty && _controller.loading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (items.isEmpty) {
      return [
        _Message(
          title: l10n.productsEmptyTitle,
          description: l10n.productsEmptyDescription,
          action: l10n.productsRemoveFilters,
          onPressed: _removeFilters,
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.large,
          AppSpacing.small,
          AppSpacing.large,
          AppSpacing.medium,
        ),
        sliver: SliverToBoxAdapter(
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.productsCount(_controller.total),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
        sliver: SliverOpacity(
          opacity: _controller.loading ? .5 : 1,
          sliver: SliverLayoutBuilder(
            builder: (context, bounds) {
              final columns = (bounds.crossAxisExtent / 220).ceil().clamp(2, 5);
              return SliverList.separated(
                itemCount: (items.length / columns).ceil(),
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.xLarge),
                itemBuilder: (_, row) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: AppSpacing.medium),
                      Expanded(
                        child: row * columns + column < items.length
                            ? _ProductTile(items[row * columns + column])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.large,
            AppSpacing.large,
            AppSpacing.large,
            AppSpacing.large + MediaQuery.paddingOf(context).bottom,
          ),
          child: Center(
            child: _controller.loadingMore
                ? const CircularProgressIndicator()
                : _controller.moreFailed
                ? TextButton(
                    onPressed: () => _controller.loadMore(retry: true),
                    child: Text(l10n.productsRetry),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    ];
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.text});

  final ProductCatalogController controller;
  final TextEditingController text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    );
    final active = controller.activeFilters;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: text,
            onChanged: controller.search,
            maxLength: 60,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.productsSearchHint,
              counterText: '',
              isDense: true,
              constraints: const BoxConstraints(minHeight: 48),
              contentPadding: const EdgeInsets.symmetric(
                vertical: AppSpacing.small,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.onSurfaceVariant,
              ),
              filled: true,
              fillColor: colors.surface,
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xSmall),
        Badge(
          isLabelVisible: active > 0,
          backgroundColor: colors.primary,
          textColor: colors.onPrimary,
          label: Text('$active'),
          child: IconButton(
            tooltip: l10n.productsFilters,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(48),
              backgroundColor: colors.surface,
              foregroundColor: colors.primary,
              disabledBackgroundColor: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: controller.catalog == null
                ? null
                : () => ProductFilterSheet.open(context, controller),
            icon: const Icon(Icons.tune_rounded),
          ),
        ),
      ],
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.controller});

  final ProductCatalogController controller;

  @override
  Widget build(BuildContext context) {
    final categories = controller.catalog?.categories ?? const [];
    if (categories.isEmpty) return const SizedBox.shrink();
    final filter = controller.filter;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
      child: Row(
        spacing: AppSpacing.xSmall,
        children: [
          GymFilterPill(
            label: AppLocalizations.of(context).productsAll,
            selected: filter.category == null,
            onPressed: () => controller.apply(filter.withCategory(null)),
          ),
          for (final category in categories)
            GymFilterPill(
              label: category.name,
              selected: filter.category == category.name,
              onPressed: () => controller.apply(filter.withCategory(category)),
            ),
        ],
      ),
    );
  }
}

class _ActiveFilters extends StatelessWidget {
  const _ActiveFilters({required this.controller});

  final ProductCatalogController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filter = controller.filter;
    final price = filter.maxPriceMinor;
    final active = [
      if (filter.type case final type?) (type, filter.withType(null)),
      if (price != null)
        (
          l10n.productsUpTo(productPrice(price, cents: false)),
          filter.withMaxPrice(null),
        ),
    ];
    if (active.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xSmall),
      child: Wrap(
        spacing: AppSpacing.xSmall,
        runSpacing: AppSpacing.xSmall,
        children: [
          for (final (label, without) in active)
            GymFilterPill.removable(
              label: label,
              removeLabel: l10n.productsRemoveFilter(label),
              onRemoved: () => controller.apply(without),
            ),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile(this.product);

  final GymProduct product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ProductDetailSheet.open(context, product),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ProductPhoto(product: product, radius: 22),
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                product.name,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Text(
                productPrice(product.priceMinor),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  letterSpacing: 0,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    this.description,
    required this.action,
    required this.onPressed,
  });

  final String title;
  final String? description;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (description case final description?) ...[
              const SizedBox(height: AppSpacing.xSmall),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.medium),
            TextButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
