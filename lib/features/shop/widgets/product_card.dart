import 'package:flutter/material.dart';
import 'package:creator_studio/core/widgets/aurora_cards.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';

/// Shop grid item, rebuilt on the Aurora Shop Card (spec section 9.5).
///
/// The catalogue has no real product photos — [ProductModel.images]
/// holds emoji stand-ins — so the emoji is passed as the card's
/// [AuroraShopCard.imagePlaceholder]. Everything else maps 1:1: name,
/// rating, price + struck-through old price, and a warning discount
/// badge computed from the old price. The floating 40px cart button
/// has no cart system behind it yet: when the parent does not supply
/// [onAddToCart], tapping it shows a short "Added to cart"
/// confirmation instead of doing nothing.
class ProductCard extends StatelessWidget {
  final ProductModel product;

  /// Optional cart handler. When null, a SnackBar confirmation is
  /// shown (the repo has no cart system yet).
  final void Function(ProductModel product)? onAddToCart;

  const ProductCard({super.key, required this.product, this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    final imageEmoji = product.images.isNotEmpty ? product.images[0] : '📦';
    final discountLabel = product.oldPrice != null && product.oldPrice! > 0
        ? '-${((1 - product.price / product.oldPrice!) * 100).round()}%'
        : null;
    return AuroraShopCard(
      imagePlaceholder:
          Text(imageEmoji, style: const TextStyle(fontSize: 48)),
      name: product.name,
      rating: product.rating,
      reviewCount: product.reviewCount,
      priceLabel: '\$${product.price}',
      originalPriceLabel:
          product.oldPrice != null ? '\$${product.oldPrice}' : null,
      discountLabel: discountLabel,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product)),
      ),
      onAddToCart: () {
        if (onAddToCart != null) {
          onAddToCart!(product);
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${product.name} added to cart')),
        );
      },
    );
  }
}
