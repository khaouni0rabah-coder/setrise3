import 'package:flutter/material.dart';

import '../controllers/checkout_controller.dart';
import '../models/commerce_models.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_feedback.dart';
import 'cart_screen.dart';

/// شاشة نجاح الطلب (لحظة إنجاز نادرة ⇒ حركة معبّرة مقيدة) + سجل
/// الطلبات بخط زمني صادق، إلغاء قبل الشحن، وإعادة طلب حقيقية للسلة.

class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final ShopOrder order;

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: ShopMotion.emphasis,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ShopMotion.reduced(context)) {
      _ring.value = 1;
    } else if (!_ring.isAnimating && !_ring.isCompleted) {
      _ring.forward();
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final order = widget.order;

    Widget infoTile(IconData icon, String label, String value) =>
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.outline),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: p.brand),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.labelSmall),
                    const SizedBox(height: 2),
                    Text(value,
                        style: text.titleSmall!
                            .copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('تم الطلب'),
        actions: [
          IconButton(
            tooltip: 'إغلاق',
            onPressed: () =>
                Navigator.popUntil(context, (r) => r.isFirst),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              SizedBox(
                width: 120,
                height: 120,
                child: AnimatedBuilder(
                  animation: _ring,
                  builder: (context, _) {
                    final t =
                        ShopMotion.enter.transform(_ring.value);
                    return CustomPaint(
                      painter: _SuccessRing(
                        progress: t,
                        color: p.success,
                        track: p.successSoft,
                      ),
                      child: Center(
                        child: Opacity(
                          opacity:
                              ((t - 0.45) / 0.55).clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: 0.7 + 0.3 * t,
                            child: Icon(
                                Icons.check_circle_rounded,
                                size: 62,
                                color: p.success),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Text('تم تأكيد طلبك!',
                  textAlign: TextAlign.center,
                  style: text.headlineSmall!
                      .copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              SelectableText(
                'رقم الطلب: ${order.id}',
                textAlign: TextAlign.center,
                style: text.bodyMedium!
                    .copyWith(color: p.inkSecondary),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      order.isCod ? p.warningSoft : p.successSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      order.isCod
                          ? Icons.payments_rounded
                          : Icons.verified_rounded,
                      size: 20,
                      color:
                          order.isCod ? p.warning : p.successDeep,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        order.isCod
                            ? 'الدفع عند الاستلام — جهّز ${ShopFormat.price(order.total)} عند وصول المندوب'
                            : 'مدفوع بالكامل — ${ShopFormat.price(order.total)}',
                        style: text.labelMedium!.copyWith(
                          color: order.isCod
                              ? p.ink
                              : p.successDeep,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              infoTile(
                Icons.schedule_rounded,
                'التسليم المتوقع',
                '${ShopFormat.date(order.estimatedDelivery)} (خلال ${order.etaDays} أيام)',
              ),
              const SizedBox(height: 8),
              infoTile(Icons.location_on_rounded, 'التوصيل إلى',
                  '${order.address.label} — ${order.address.formatted}'),
              const SizedBox(height: 8),
              infoTile(Icons.inventory_2_rounded, 'القطع',
                  '${order.itemCount} قطعة'),
              const SizedBox(height: 10),
              Text(
                'طلب تجريبي محلي — لا دفع حقيقي ولا شحن فعلي.',
                style: text.labelSmall,
              ),
              const SizedBox(height: 22),
              ShopBusyButton(
                label: 'تتبع الطلب',
                icon: Icons.local_shipping_rounded,
                onPressed: () => Navigator.pushReplacement(
                  context,
                  ShopMotion.route(OrdersScreen(
                      highlightOrderId: order.id)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.popUntil(context, (r) => r.isFirst),
                  icon: const Icon(Icons.storefront_rounded, size: 18),
                  label: const Text('متابعة التسوق'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessRing extends CustomPainter {
  const _SuccessRing({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = track,
    );
    canvas.drawArc(
      rect,
      -3.14159265 / 2,
      2 * 3.14159265 * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_SuccessRing old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track;
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, this.highlightOrderId, this.onBrowse});

  final String? highlightOrderId;
  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: s.checkout,
      builder: (context, _) {
        final orders = s.checkout.orders;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('طلباتي'),
                if (orders.isNotEmpty)
                  Text('${orders.length} طلب',
                      style: text.labelSmall),
              ],
            ),
          ),
          body: orders.isEmpty
              ? ShopEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'لا توجد طلبات بعد',
                  message: 'طلباتك ستظهر هنا فور تأكيد أول طلب.',
                  actionLabel: 'تسوّق الآن',
                  onAction:
                      onBrowse ?? () => Navigator.maybePop(context),
                )
              : ListView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: orders.length,
                  itemBuilder: (_, i) => _OrderCard(
                    order: orders[i],
                    checkout: s.checkout,
                    initiallyExpanded:
                        orders[i].id == highlightOrderId,
                  ),
                ),
        );
      },
    );
  }
}

class _OrderCard extends StatefulWidget {
  const _OrderCard({
    required this.order,
    required this.checkout,
    this.initiallyExpanded = false,
  });

  final ShopOrder order;
  final CheckoutController checkout;
  final bool initiallyExpanded;

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  late bool _expanded = widget.initiallyExpanded;

  bool get _cancellable =>
      widget.order.status == OrderStatus.confirmed ||
      widget.order.status == OrderStatus.packed;

  Future<void> _cancel() async {
    final p = context.shop;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الطلب؟'),
        content: const Text(
            'يمكن الإلغاء قبل الشحن فقط، ولن تُخصم أي رسوم.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: p.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final ok = widget.checkout.cancelOrder(widget.order.id);
      ShopToast.show(
        context,
        ok ? 'أُلغي الطلب بنجاح' : 'تعذر الإلغاء في هذه المرحلة',
        tone: ok ? ShopToastTone.success : ShopToastTone.warning,
      );
    }
  }

  void _reorder() {
    final added = widget.checkout.reorder(widget.order);
    if (added > 0) {
      ShopHaptics.confirm();
      ShopToast.show(
        context,
        'أُضيفت $added منتجات إلى السلة',
        tone: ShopToastTone.success,
        actionLabel: 'عرض السلة',
        onAction: () => Navigator.push(
            context, ShopMotion.route(const CartScreen())),
      );
    } else {
      ShopToast.show(
        context,
        'منتجات هذا الطلب غير متوفرة حاليًا',
        tone: ShopToastTone.warning,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final order = widget.order;
    final statusColor = switch (order.status) {
      OrderStatus.cancelled => p.danger,
      OrderStatus.delivered => p.successDeep,
      _ => p.trust,
    };
    final statusSoft = switch (order.status) {
      OrderStatus.cancelled => p.dangerSoft,
      OrderStatus.delivered => p.successSoft,
      _ => p.trustSoft,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.outline),
        ),
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: statusSoft,
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                      child: Icon(order.status.icon,
                          size: 22, color: statusColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(order.id,
                              style: text.titleSmall!.copyWith(
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text(
                            '${ShopFormat.date(order.placedAt)} · ${order.itemCount} قطعة',
                            style: text.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(ShopFormat.price(order.total),
                            style: text.labelLarge!
                                .copyWith(color: p.priceColor)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusSoft,
                            borderRadius:
                                BorderRadius.circular(6),
                          ),
                          child: Text(order.status.label,
                              style: text.labelSmall!.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10)),
                        ),
                      ],
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: ShopMotion.d(
                          context, ShopMotion.fast),
                      child: Icon(Icons.expand_more_rounded,
                          color: p.inkTertiary),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: ShopMotion.d(context, ShopMotion.standard),
              curve: ShopMotion.enter,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(
                          14, 0, 14, 14),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Divider(color: p.outline),
                          const SizedBox(height: 6),
                          for (final line in order.lines)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(
                                      vertical: 4),
                              child: Row(
                                children: [
                                  ProductArtThumb(
                                    icon: line.artIcon,
                                    seed: line.artSeed,
                                    size: 40,
                                    radius: 10,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(line.title,
                                        maxLines: 1,
                                        overflow: TextOverflow
                                            .ellipsis,
                                        style:
                                            text.bodySmall),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('×${line.quantity}',
                                      style: text.labelMedium!
                                          .copyWith(
                                              fontWeight:
                                                  FontWeight
                                                      .w800)),
                                ],
                              ),
                            ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 16,
                                  color: p.inkTertiary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${order.address.label} — ${order.address.formatted}',
                                  style: text.labelSmall,
                                ),
                              ),
                            ],
                          ),
                          if (order.isCod &&
                              !order.paid &&
                              order.status !=
                                  OrderStatus.cancelled) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding:
                                  const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: p.warningSoft,
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.payments_rounded,
                                      size: 16,
                                      color: p.warning),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'ادفع ${ShopFormat.price(order.total)} عند الاستلام',
                                      style: text.labelSmall!
                                          .copyWith(
                                              fontWeight:
                                                  FontWeight
                                                      .w700),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          _Timeline(order: order),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (_cancellable)
                                OutlinedButton.icon(
                                  onPressed: _cancel,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: p.danger,
                                    side: BorderSide(
                                        color: p.danger
                                            .withOpacity(0.5)),
                                  ),
                                  icon: const Icon(
                                      Icons.cancel_outlined,
                                      size: 16),
                                  label:
                                      const Text('إلغاء الطلب'),
                                ),
                              const Spacer(),
                              FilledButton.tonalIcon(
                                onPressed: _reorder,
                                icon: const Icon(
                                    Icons.replay_rounded,
                                    size: 16),
                                label:
                                    const Text('إعادة الطلب'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// خط زمني صادق: مراحل مكتملة/حالية/قادمة من حالة الطلب الفعلية،
/// بلا طوابع زمنية مُختلقة لكل مرحلة — فقط موعد التسليم المقدّر.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    if (order.status == OrderStatus.cancelled) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.dangerSoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel_rounded, size: 18, color: p.danger),
            const SizedBox(width: 8),
            Text('أُلغي هذا الطلب',
                style: text.labelMedium!
                    .copyWith(color: p.danger)),
          ],
        ),
      );
    }

    const steps = [
      OrderStatus.confirmed,
      OrderStatus.packed,
      OrderStatus.shipped,
      OrderStatus.outForDelivery,
      OrderStatus.delivered,
    ];
    final current = order.status.step;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Icon(
                    i < current
                        ? Icons.check_circle_rounded
                        : (i == current
                            ? steps[i].icon
                            : Icons.radio_button_unchecked_rounded),
                    size: 20,
                    color: i < current
                        ? p.success
                        : (i == current
                            ? p.brand
                            : p.inkDisabled),
                  ),
                  if (i < steps.length - 1)
                    Container(
                      width: 2,
                      height: 26,
                      color: i < current
                          ? p.success
                          : p.outline,
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].label,
                        style: text.titleSmall!.copyWith(
                          fontWeight: i == current
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: i <= current
                              ? p.ink
                              : p.inkTertiary,
                        ),
                      ),
                      if (i == current)
                        Text('الحالة الحالية',
                            style: text.labelSmall!
                                .copyWith(color: p.brand)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        Row(
          children: [
            Icon(Icons.event_rounded,
                size: 16, color: p.inkTertiary),
            const SizedBox(width: 6),
            Text(
              'التسليم المتوقع: ${ShopFormat.date(order.estimatedDelivery)}',
              style: text.labelSmall,
            ),
          ],
        ),
      ],
    );
  }
}
