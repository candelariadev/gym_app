import 'package:flutter/material.dart';
import 'package:gymsas_products/gymsas_products.dart';

/// Product photos have a white background, also in the dark theme.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto({super.key, required this.product, required this.radius});

  final GymProduct product;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: ColoredBox(
      color: Colors.white,
      child: Image.memory(
        product.image,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 40,
            color: Colors.black38,
          ),
        ),
      ),
    ),
  );
}
