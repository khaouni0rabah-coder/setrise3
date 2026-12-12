// lib/features/shop/widgets/cart_item.dart
// مع أزرار +/−/حذف

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/cart_model.dart';
import '../services/cart_service.dart';
import 'shop_product_image.dart';

class CartItemWidget extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback? onChanged;

  const CartItemWidget({super.key, required this.item, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cart = CartService();
    final imageSource = item.product.images.isNotEmpty ? item.product.images.first : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.shopColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ShopProductImage(
              source: imageSource,
              width: 68,
              height: 68,
              fallbackFontSize: 34,
              fallbackColor: context.shopColors.surface,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name,
                  style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w600),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('\$${item.product.price} × ${item.quantity}',
                  style: TextStyle(color: context.shopColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 8),
                Row(children: [
                  _qtyBtn(context, icon: Icons.remove, onTap: () {
                    cart.decrement(item.product.id);
                    onChanged?.call();
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('${item.quantity}',
                      style: TextStyle(color: context.shopColors.textPrimary, fontWeight: FontWeight.w700)),
                  ),
                  _qtyBtn(context, icon: Icons.add, onTap: () {
                    cart.increment(item.product.id);
                    onChanged?.call();
                  }),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      cart.removeFromCart(item.product.id);
                      onChanged?.call();
                    },
                    child: Icon(Icons.delete_outline, color: context.shopColors.error, size: 22),
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('\$${item.totalPrice.toStringAsFixed(2)}',
            style: TextStyle(color: context.shopColors.brandViolet, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _qtyBtn(BuildContext context, {required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: context.shopColors.background, borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.shopColors.divider)),
        child: Icon(icon, color: context.shopColors.textPrimary, size: 16),
      ),
    );
  }
}
