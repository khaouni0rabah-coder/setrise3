import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/shop_card.dart';
import '../models/product_model.dart';
import '../screens/product_detail_screen.dart';
import '../services/cart_service.dart';
import 'shop_product_image.dart';

/// Shop grid item using Aurora's shared product card and real image assets.
class ProductCard extends StatelessWidget {
  final ProductModel product;

  /// Optional override for a parent that needs custom cart handling.
  /// When omitted, the shared CartService singleton is used.
  final void Function(ProductModel product)? onAddToCart;

  const ProductCard({super.key, required this.product, this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    final imageSource = product.images.isNotEmpty ? product.images.first : null;
    final imageProvider = ShopProductImage.providerFor(imageSource);
    final discountLabel = product.oldPrice != null && product.oldPrice! > 0
        ? '-${((1 - product.price / product.oldPrice!) * 100).round()}%'
        : null;

    return AuroraShopCard(
      image: imageProvider,
      imagePlaceholder: imageProvider == null
          ? ShopProductImage(
              source: imageSource,
              fallbackFontSize: 48,
            )
          : null,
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
          builder: (_) => ProductDetailScreen(product: product),
        ),
      ),
      onAddToCart: () => _addToCart(context),
    );
  }

  void _addToCart(BuildContext context) {
    if (product.stock <= 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('هذا المنتج غير متوفر حالياً')),
        );
      return;
    }

    final customHandler = onAddToCart;
    if (customHandler != null) {
      customHandler(product);
    } else {
      CartService().addItem(product);
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('تمت إضافة ${product.name} إلى السلة')),
      );
  }
}
