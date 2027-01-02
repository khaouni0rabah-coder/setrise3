import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/cart_service.dart';
import '../services/shop_service.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/cart_controls.dart';
import '../widgets/price_tag.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_feedback.dart';
import 'checkout_screen.dart';

/// السلة: تحديد كلي/جزئي، سحب للحذف مع تراجع حقيقي، عدّادات كمية
/// بحد المخزون، مقياس الشحن المجاني، كوبونات، وإجماليات شفافة تشمل
/// رسوم الدفع عند الاستلام قبل التأكيد.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.onBrowse});

  final VoidCallback? onBrowse;

  void _removeLine(BuildContext context, CartService cart, CartLine line) {
    cart.remove(line.id);
    ShopToast.show(
      context,
      'حُذف المنتج من السلة',
      actionLabel: 'تراجع',
      onAction: cart.undoRemove,
    );
  }

  void _removeSelected(BuildContext context, CartService cart) {
    final n = cart.selectedCount;
    cart.removeSelected();
    ShopHaptics.threshold();
    ShopToast.show(
      context,
      'حُذفت $n منتجات من السلة',
      actionLabel: 'تراجع',
      onAction: cart.undoRemove,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([s.cart, s.shop]),
      builder: (context, _) {
        final cart = s.cart;
        final totals = cart.totals;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('سلة التسوق'),
                if (!cart.isEmpty)
                  Text('${cart.badgeCount} قطعة',
                      style: text.labelSmall),
              ],
            ),
            actions: [
              if (cart.selectedCount > 0)
                TextButton.icon(
                  onPressed: () => _removeSelected(context, cart),
                  style: TextButton.styleFrom(foregroundColor: p.deal),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text('حذف (${cart.selectedCount})'),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: cart.isEmpty
              ? ShopEmptyState(
                  icon: Icons.shopping_cart_outlined,
                  title: 'سلتك فارغة',
                  message: 'اكتشف العروض الخاطفة واملأ سلتك بما يعجبك.',
                  actionLabel: 'تسوّق الآن',
                  onAction: onBrowse ??
                      () => Navigator.maybePop(context),
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          Checkbox(
                            value: cart.allSelected,
                            onChanged: (v) =>
                                cart.setAllSelected(v ?? false),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () =>
                                cart.setAllSelected(!cart.allSelected),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 8),
                              child: Text('تحديد الكل',
                                  style: text.bodyMedium),
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                                end: 8),
                            child: Text(
                              '${cart.selectedCount}/${cart.lines.length} محدد',
                              style: text.labelSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _FreeShippingMeter(subtotal: totals.subtotal),
                    for (final line in cart.lines)
                      Dismissible(
                        key: ValueKey('dismiss-${line.id}'),
                        direction: DismissDirection.endToStart,
                        background: const _DeleteBackground(),
                        onDismissed: (_) =>
                            _removeLine(context, cart, line),
                        child: _CartLineTile(
                          line: line,
                          cart: cart,
                          onRemove: () =>
                              _removeLine(context, cart, line),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: _CouponSection(cart: cart, shop: s.shop),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: _TotalsCard(totals: totals),
                    ),
                  ],
                ),
          bottomNavigationBar: cart.isEmpty
              ? null
              : Container(
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(top: BorderSide(color: p.outline)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Text(
                                'الإجمالي (${totals.itemCount} قطعة)',
                                style: text.bodySmall,
                              ),
                              const Spacer(),
                              AnimatedSwitcher(
                                duration: ShopMotion.d(
                                    context, ShopMotion.micro),
                                child: Text(
                                  ShopFormat.price(totals.total),
                                  key: ValueKey(totals.total),
                                  style: text.titleMedium!.copyWith(
                                    color: p.priceColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ShopBusyButton(
                            label: 'إتمام الشراء',
                            icon: Icons.shopping_bag_rounded,
                            onPressed: cart.selectedLines.isEmpty
                                ? null
                                : () {
                                    ShopHaptics.select();
                                    Navigator.push(
                                      context,
                                      ShopMotion.route(
                                          const CheckoutScreen()),
                                    );
                                  },
                          ),
                          AnimatedSize(
                            duration: ShopMotion.d(
                                context, ShopMotion.fast),
                            child: cart.selectedLines.isEmpty
                                ? Padding(
                                    padding:
                                        const EdgeInsets.only(top: 6),
                                    child: Text(
                                      'حدد منتجًا واحدًا على الأقل للمتابعة',
                                      style: text.labelSmall!
                                          .copyWith(color: p.warning),
                                    ),
                                  )
                                : const SizedBox(width: double.infinity),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsetsDirectional.only(end: 24),
      alignment: AlignmentDirectional.centerEnd,
      decoration: BoxDecoration(
        color: p.danger,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_rounded, color: Colors.white, size: 22),
          SizedBox(width: 6),
          Text('حذف',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _FreeShippingMeter extends StatelessWidget {
  const _FreeShippingMeter({required this.subtotal});

  final double subtotal;

  @override
  Widget build(BuildContext context) {
    if (subtotal <= 0) return const SizedBox.shrink();
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final remaining = ShopConstants.freeShippingThreshold - subtotal;
    final free = remaining <= 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: free ? p.successSoft : p.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.local_shipping_rounded,
                    size: 18,
                    color: free ? p.successDeep : p.brand),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    free
                        ? 'رائع! طلبك مؤهل للشحن المجاني'
                        : 'أضف ${ShopFormat.price(remaining)} للحصول على شحن مجاني',
                    style: text.labelMedium!.copyWith(
                      color: free ? p.successDeep : p.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (free)
                  Icon(Icons.check_circle_rounded,
                      size: 18, color: p.successDeep),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                    begin: 0,
                    end: (subtotal /
                            ShopConstants.freeShippingThreshold)
                        .clamp(0.0, 1.0)),
                duration: ShopMotion.d(context, ShopMotion.slow),
                curve: ShopMotion.enter,
                builder: (context, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  backgroundColor: p.outline,
                  color: free ? p.success : p.brand,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({
    required this.line,
    required this.cart,
    required this.onRemove,
  });

  final CartLine line;
  final CartService cart;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final cap = line.product.stock.clamp(1, ShopConstants.maxPerLine);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.outline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: line.selected,
              onChanged: (_) => cart.toggleSelected(line.id),
            ),
            ProductArtThumb(
              icon: line.product.artIcon,
              seed: line.product.artSeed,
              size: 64,
              radius: 12,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          line.product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall!
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      SizedBox(
                        width: 36,
                        height: 36,
                        child: IconButton(
                          tooltip: 'حذف المنتج',
                          padding: EdgeInsets.zero,
                          iconSize: 19,
                          onPressed: onRemove,
                          icon: Icon(Icons.delete_outline_rounded,
                              color: p.inkTertiary),
                        ),
                      ),
                    ],
                  ),
                  if (line.variantLabel.isNotEmpty)
                    Text(line.variantLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall),
                  const SizedBox(height: 6),
                  PriceTag(
                    price: line.unitPrice,
                    size: PriceSize.sm,
                    showDiscount: false,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      QuantityStepper(
                        value: line.quantity,
                        min: 1,
                        max: cap,
                        compact: true,
                        onChanged: (v) =>
                            cart.setQuantity(line.id, v),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          ShopFormat.price(line.lineTotal),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelLarge!
                              .copyWith(color: p.priceColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CouponSection extends StatelessWidget {
  const _CouponSection({required this.cart, required this.shop});

  final CartService cart;
  final ShopService shop;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final coupon = cart.coupon;

    if (coupon == null) {
      return OutlinedButton.icon(
        onPressed: () =>
            CouponSheet.show(context, cart: cart, shop: shop),
        icon: Icon(Icons.confirmation_number_rounded,
            size: 18, color: p.coupon),
        label: const Text('أضف كوبون خصم'),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.couponSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.coupon.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.confirmation_number_rounded,
              size: 22, color: p.coupon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(coupon.code,
                    style: text.titleSmall!.copyWith(
                        color: p.coupon,
                        fontWeight: FontWeight.w800)),
                Text(coupon.description, style: text.labelSmall),
                if (!cart.couponIsActive)
                  Text(
                    'غير مفعّل الآن — الحد الأدنى ${ShopFormat.price(coupon.minSubtotal)}',
                    style:
                        text.labelSmall!.copyWith(color: p.warning),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'إزالة الكوبون',
            onPressed: cart.removeCoupon,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

/// شيت الكوبونات — عام يُستخدم من السلة ومن إتمام الشراء.
abstract final class CouponSheet {
  static void show(
    BuildContext context, {
    required CartService cart,
    required ShopService shop,
  }) {
    ShopSheet.show(
      context,
      child: _CouponForm(cart: cart, shop: shop),
    );
  }
}

class _CouponForm extends StatefulWidget {
  const _CouponForm({required this.cart, required this.shop});

  final CartService cart;
  final ShopService shop;

  @override
  State<_CouponForm> createState() => _CouponFormState();
}

class _CouponFormState extends State<_CouponForm> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply(String code) {
    final res = widget.cart.applyCoupon(code);
    if (res == CouponResult.applied) {
      ShopHaptics.confirm();
      Navigator.pop(context);
      ShopToast.show(
        context,
        'تم تطبيق الكوبون ${code.trim().toUpperCase()}',
        tone: ShopToastTone.success,
      );
      return;
    }
    setState(() {
      _error = switch (res) {
        CouponResult.notFound => 'الكود غير صحيح — تحقق منه وحاول مجددًا',
        CouponResult.expired => 'انتهت صلاحية هذا الكوبون',
        CouponResult.belowMinimum =>
          'سلتك المحددة أقل من الحد الأدنى لهذا الكوبون',
        CouponResult.emptyCart => 'حدد منتجات في السلة أولًا',
        CouponResult.applied => null,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.8;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShopSheetHandle(),
            const ShopSheetHeader('كوبونات الخصم'),
            TextField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: _apply,
              decoration: InputDecoration(
                labelText: 'أدخل كود الخصم',
                errorText: _error,
                prefixIcon: const Icon(Icons.confirmation_number_outlined,
                    size: 20),
              ),
            ),
            const SizedBox(height: 10),
            ShopBusyButton(
              label: 'تطبيق الكود',
              icon: Icons.check_rounded,
              onPressed: () => _apply(_code.text),
            ),
            const SizedBox(height: 16),
            Text('كوبونات متاحة لك',
                style: text.titleSmall!
                    .copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final coupon in widget.shop.coupons)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.couponSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.local_offer_rounded,
                          size: 20, color: p.coupon),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(coupon.code,
                                style: text.titleSmall!.copyWith(
                                    color: p.coupon,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(coupon.description,
                                style: text.labelSmall),
                            Text(
                              'حد أدنى ${ShopFormat.price(coupon.minSubtotal)}',
                              style: text.labelSmall!
                                  .copyWith(color: p.inkTertiary),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => _apply(coupon.code),
                        child: const Text('تطبيق'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.totals});

  final CartTotals totals;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.outline),
      ),
      child: Column(
        children: [
          ShopTotalRow(
              'المجموع الفرعي', ShopFormat.price(totals.subtotal)),
          if (totals.discount > 0)
            ShopTotalRow('خصم الكوبون',
                '- ${ShopFormat.price(totals.discount)}',
                color: p.successDeep),
          ShopTotalRow(
            'الشحن',
            totals.shipping == 0
                ? 'مجاني'
                : ShopFormat.price(totals.shipping),
            color: totals.shipping == 0 ? p.successDeep : null,
          ),
          if (totals.codFee > 0)
            ShopTotalRow('رسوم الدفع عند الاستلام',
                ShopFormat.price(totals.codFee)),
          const Divider(height: 18),
          ShopTotalRow('الإجمالي', ShopFormat.price(totals.total),
              emphasis: true),
          if (totals.savings > 0) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SavingsBadge(amount: totals.savings),
            ),
          ],
        ],
      ),
    );
  }
}
