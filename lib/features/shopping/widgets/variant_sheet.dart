import 'dart:async';

import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import 'cart_controls.dart';
import 'price_tag.dart';
import 'product_art.dart';
import 'shop_feedback.dart';

/// شيت خيارات المنتج: سعر حي يتغير مع الخيارات، مخزون صادق، كمية
/// بحد أقصى حقيقي، ووضعان: إضافة للسلة (تعود بنتيجة AddResult) أو
/// "اشترِ الآن" (يعزل تحديد السلة لهذا الخط ثم يعود ليستدعي Checkout).
abstract final class VariantSheet {
  static Future<AddResult?> show(
    BuildContext context, {
    required Product product,
    required CartService cart,
    bool buyNow = false,
    Map<String, String>? initialOptions,
  }) =>
      ShopSheet.show<AddResult>(
        context,
        child: _VariantForm(
          product: product,
          cart: cart,
          buyNow: buyNow,
          initialOptions: initialOptions,
        ),
      );
}

class _VariantForm extends StatefulWidget {
  const _VariantForm({
    required this.product,
    required this.cart,
    required this.buyNow,
    this.initialOptions,
  });

  final Product product;
  final CartService cart;
  final bool buyNow;
  final Map<String, String>? initialOptions;

  @override
  State<_VariantForm> createState() => _VariantFormState();
}

class _VariantFormState extends State<_VariantForm> {
  late final Map<String, String> _options = {
    for (final g in widget.product.variantGroups)
      g.id: widget.initialOptions?[g.id] ?? g.options.first.id,
  };
  int _qty = 1;
  Timer? _popTimer;

  @override
  void dispose() {
    _popTimer?.cancel();
    super.dispose();
  }

  double get _unitPrice {
    var delta = 0.0;
    for (final g in widget.product.variantGroups) {
      for (final o in g.options) {
        if (o.id == _options[g.id]) delta += o.priceDelta;
      }
    }
    return widget.product.price + delta;
  }

  int get _cap =>
      widget.product.stock.clamp(0, ShopConstants.maxPerLine);

  void _onAdded(AddResult result) {
    if (result == AddResult.outOfStock) return;
    // نترك حالة "أضيفت" على الزر تُرى لحظة، ثم نعود بالنتيجة للمستدعي.
    _popTimer?.cancel();
    _popTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) Navigator.pop(context, result);
    });
  }

  void _buyNow() {
    if (_cap <= 0) return;
    widget.cart.setAllSelected(false);
    final result = widget.cart.add(
      widget.product,
      options: Map.of(_options),
      quantity: _qty,
    );
    ShopHaptics.confirm();
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final product = widget.product;
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShopSheetHandle(),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductArtThumb(
                  icon: product.artIcon,
                  seed: product.artSeed,
                  size: 84,
                  radius: 16,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PriceTag(
                        price: _unitPrice,
                        compareAt: product.compareAtPrice,
                        showDiscount: false,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.outOfStock
                            ? 'نفدت الكمية'
                            : product.lowStock
                                ? 'بقي ${product.stock} فقط'
                                : 'متوفر (${product.stock} قطعة)',
                        style: text.labelSmall!.copyWith(
                          color: product.outOfStock
                              ? p.danger
                              : product.lowStock
                                  ? p.warning
                                  : p.successDeep,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (widget.buyNow) ...[
                        const SizedBox(height: 6),
                        Text(
                          'شراء مباشر — سيُحدَّد هذا المنتج فقط في السلة عند الدفع.',
                          style: text.labelSmall!.copyWith(color: p.trust),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final group in product.variantGroups) ...[
              Text(group.name,
                  style: text.titleSmall!
                      .copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in group.options)
                    _OptionChip(
                      option: option,
                      selected: _options[group.id] == option.id,
                      onTap: () {
                        ShopHaptics.select();
                        setState(() => _options[group.id] = option.id);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                Text('الكمية',
                    style: text.titleSmall!
                        .copyWith(fontWeight: FontWeight.w800)),
                const Spacer(),
                QuantityStepper(
                  value: _qty,
                  min: 1,
                  max: _cap < 1 ? 1 : _cap,
                  onChanged: (v) => setState(() => _qty = v),
                ),
              ],
            ),
            if (_cap > 0 && _qty >= _cap) ...[
              const SizedBox(height: 6),
              Text('هذا هو الحد الأقصى المتاح من المخزون.',
                  style: text.labelSmall),
            ],
            const SizedBox(height: 16),
            if (widget.buyNow)
              ShopBusyButton(
                label:
                    'اشترِ الآن — ${ShopFormat.price(_unitPrice * _qty)}',
                icon: Icons.bolt_rounded,
                onPressed: _cap <= 0 ? null : _buyNow,
              )
            else
              AddToCartButton(
                product: product,
                cart: widget.cart,
                options: Map.of(_options),
                quantity: _qty,
                expanded: true,
                label: 'أضف للسلة — ${ShopFormat.price(_unitPrice * _qty)}',
                onResult: _onAdded,
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final VariantOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: ExcludeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration: ShopMotion.d(context, ShopMotion.micro),
            curve: ShopMotion.standardCurve,
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? p.brandSoft : p.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? p.brand : p.outline,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (option.swatch != null) ...[
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: option.swatch,
                      shape: BoxShape.circle,
                      border: Border.all(color: p.outlineStrong),
                    ),
                  ),
                  const SizedBox(width: 7),
                ],
                Text(
                  option.label,
                  style: text.labelMedium!.copyWith(
                    color: selected ? p.brandDeep : p.ink,
                    fontWeight:
                        selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
                if (option.priceDelta != 0) ...[
                  const SizedBox(width: 4),
                  Text('+${ShopFormat.price(option.priceDelta)}',
                      style: text.labelSmall),
                ],
                if (selected) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.check_circle_rounded,
                      size: 15, color: p.brandDeep),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
