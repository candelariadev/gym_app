import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_products/gymsas_products.dart';

import '../../../../core/branding/tenant_branding_controller.dart';
import '../../../../l10n/app_localizations.dart';
import 'product_photo.dart';
import 'product_price.dart';
import 'product_sheet.dart';

class ProductDetailSheet extends StatelessWidget {
  const ProductDetailSheet({super.key, required this.product});

  final GymProduct product;

  static Future<void> open(BuildContext context, GymProduct product) =>
      showProductSheet<void>(
        context,
        (_) => ProductDetailSheet(product: product),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final group = [?product.category, ?product.type].join(', ');
    return ProductSheet(
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 326),
            child: AspectRatio(
              aspectRatio: 1,
              child: ProductPhoto(product: product, radius: 22),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.large),
        if (group.isNotEmpty) ...[
          Text(
            group,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xSmall),
        ],
        Semantics(
          header: true,
          child: Text(product.name, style: theme.textTheme.headlineLarge),
        ),
        const SizedBox(height: AppSpacing.xSmall),
        Text(
          AppLocalizations.of(
            context,
          ).productPriceMxn(productPrice(product.priceMinor)),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.large),
        Text(
          AppLocalizations.of(
            context,
          ).productsAskAtDesk(TenantBrandingScope.of(context).brandName),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
