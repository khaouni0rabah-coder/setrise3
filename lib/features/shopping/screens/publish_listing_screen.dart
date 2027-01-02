import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../models/market_models.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/cart_controls.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_feedback.dart';
import 'role_gate_screen.dart';

/// نشر/تعديل إعلان ماركت بليس: فن المنتج، حالة الغرض، سعر، كمية
/// (لغير المستعمل)، ولاية، تقبل العروض، ومعاينة حية. تحقق حقول كامل،
/// والنشر يظهر فورًا في التصفح ولوحة البائع.
class PublishListingScreen extends StatefulWidget {
  const PublishListingScreen({super.key, this.editing});

  final MarketListing? editing;

  @override
  State<PublishListingScreen> createState() => _PublishListingScreenState();
}

class _PublishListingScreenState extends State<PublishListingScreen> {
  static const _icons = <IconData>[
    Icons.smartphone_rounded,
    Icons.laptop_mac_rounded,
    Icons.headphones_rounded,
    Icons.checkroom_rounded,
    Icons.directions_run_rounded,
    Icons.chair_rounded,
    Icons.kitchen_rounded,
    Icons.toys_rounded,
    Icons.pedal_bike_rounded,
    Icons.watch_rounded,
    Icons.backpack_rounded,
    Icons.music_note_rounded,
  ];

  late final _title = TextEditingController(text: widget.editing?.title ?? '');
  late final _desc =
      TextEditingController(text: widget.editing?.description ?? '');
  late final _price = TextEditingController(
      text: widget.editing == null
          ? ''
          : widget.editing!.price.toStringAsFixed(0));

  late ListingCondition _condition =
      widget.editing?.condition ?? ListingCondition.used;
  late int _iconIndex = widget.editing == null
      ? 0
      : _icons.indexOf(widget.editing!.artIcon).clamp(0, _icons.length - 1);
  late int _qty = widget.editing?.quantity ?? 1;
  late int _handling = widget.editing?.handlingDays ?? 2;
  late bool _acceptsOffers = widget.editing?.acceptsOffers ?? true;
  String? _categoryId;
  String? _wilaya;
  Map<String, String> _errors = {};
  bool _started = false;
  late final ShopServices _s;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _s = ShopScope.of(context);
    _categoryId = widget.editing?.categoryId ?? _s.shop.categories.first.id;
    _wilaya = widget.editing?.wilaya ?? _s.market.mySellerProfile?.wilaya;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _price.dispose();
    super.dispose();
  }

  int get _artSeed => widget.editing?.artSeed ?? (200 + _iconIndex * 13);

  double? get _parsedPrice =>
      double.tryParse(_price.text.trim().replaceAll(',', '.'));

  void _submit() {
    final market = _s.market;
    final me = market.mySellerProfile;
    if (me == null) return;

    final errors = <String, String>{};
    if (_title.text.trim().length < 8) {
      errors['title'] = 'عنوان واضح (8 أحرف على الأقل)';
    }
    if (_desc.text.trim().length < 20) {
      errors['desc'] = 'صف الحالة والسبب والعيوب بصدق (20 حرفًا على الأقل)';
    }
    final price = _parsedPrice;
    if (price == null || price <= 0) {
      errors['price'] = 'أدخل سعرًا صحيحًا أكبر من صفر';
    }
    if (_categoryId == null) errors['category'] = 'اختر الفئة';
    if (_wilaya == null) errors['wilaya'] = 'اختر الولاية';
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      ShopHaptics.threshold();
      return;
    }

    final effectiveQty = _condition == ListingCondition.used ? 1 : _qty;
    if (widget.editing != null) {
      market.updateListing(widget.editing!.copyWith(
        title: _title.text.trim(),
        description: _desc.text.trim(),
        categoryId: _categoryId,
        condition: _condition,
        price: price!,
        quantity: effectiveQty,
        acceptsOffers: _acceptsOffers,
        wilaya: _wilaya,
        handlingDays: _handling,
        artIcon: _icons[_iconIndex],
        artSeed: _artSeed,
        specs: {
          'الحالة': _condition.label,
          'الموقع التقريبي': _wilaya!,
          'التجهيز': '$_handling أيام',
        },
      ));
      ShopHaptics.confirm();
      Navigator.pop(context);
      ShopToast.show(context, 'حُدّث الإعلان', tone: ShopToastTone.success);
    } else {
      market.publish(
        sellerId: me.id,
        title: _title.text,
        description: _desc.text,
        categoryId: _categoryId!,
        condition: _condition,
        price: price!,
        quantity: effectiveQty,
        acceptsOffers: _acceptsOffers,
        wilaya: _wilaya!,
        handlingDays: _handling,
        artIcon: _icons[_iconIndex],
        artSeed: _artSeed,
      );
      ShopHaptics.confirm();
      Navigator.pop(context);
      ShopToast.show(context, 'نُشر إعلانك في الماركت بليس 🎉',
          tone: ShopToastTone.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final market = _s.market;
    final editing = widget.editing;

    if (!market.isSellerEnabled) {
      return Scaffold(
        appBar: AppBar(title: const Text('نشر إعلان')),
        body: ShopEmptyState(
          icon: Icons.sell_rounded,
          title: 'فعّل حساب البائع أولًا',
          message: 'حساب واحد يكفي — فعّل دور البائع وانشر فورًا.',
          actionLabel: 'تفعيل حساب البائع',
          onAction: () async {
            final ok = await Navigator.push<bool>(
              context,
              ShopMotion.route(const RoleGateScreen(setupOnly: true),
                  fullscreenDialog: true),
            );
            if (ok == true && mounted) setState(() {});
          },
        ),
      );
    }

    final categories = _s.shop.categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing == null ? 'نشر إعلان جديد' : 'تعديل الإعلان'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // ── معاينة حية ──
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.outline),
              ),
              child: Row(
                children: [
                  ProductArtThumb(
                    icon: _icons[_iconIndex],
                    seed: _artSeed,
                    size: 84,
                    radius: 14,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _title.text.trim().isEmpty
                              ? 'عنوان إعلانك يظهر هنا'
                              : _title.text.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall!
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _parsedPrice == null || _parsedPrice! <= 0
                              ? 'السعر —'
                              : ShopFormat.price(_parsedPrice!),
                          style: text.titleSmall!.copyWith(
                              color: p.priceColor,
                              fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(_condition.icon,
                                size: 13, color: p.inkTertiary),
                            const SizedBox(width: 3),
                            Text(_condition.label, style: text.labelSmall),
                            if (_acceptsOffers) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.handshake_rounded,
                                  size: 13, color: p.coupon),
                              const SizedBox(width: 3),
                              Text('يقبل العروض',
                                  style: text.labelSmall!
                                      .copyWith(color: p.coupon)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── صورة الإعلان (فن المتجر) ──
            const ShopSectionHeader('صورة الإعلان',
                icon: Icons.image_rounded),
            Text(
              'اختر الرمز الأقرب لغرضك — يولّد المتجر فنًا مميزًا له.',
              style: text.labelSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _icons.length; i++)
                  Semantics(
                    button: true,
                    selected: _iconIndex == i,
                    label: 'رمز ${i + 1}',
                    child: ExcludeSemantics(
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          ShopHaptics.select();
                          setState(() => _iconIndex = i);
                        },
                        child: AnimatedContainer(
                          duration:
                              ShopMotion.d(context, ShopMotion.micro),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: _iconIndex == i
                                ? p.brandSoft
                                : p.surfaceAlt,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _iconIndex == i
                                  ? p.brand
                                  : p.outline,
                              width: _iconIndex == i ? 1.8 : 1,
                            ),
                          ),
                          child: Icon(
                            _icons[i],
                            size: 22,
                            color: _iconIndex == i
                                ? p.brandDeep
                                : p.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _title,
              maxLength: 90,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() => _errors.remove('title')),
              decoration: InputDecoration(
                labelText: 'عنوان الإعلان',
                hintText: 'مثال: هاتف 128GB مستعمل نظيف مع العلبة',
                errorText: _errors['title'],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              maxLines: 4,
              maxLength: 600,
              onChanged: (_) => setState(() => _errors.remove('desc')),
              decoration: InputDecoration(
                labelText: 'الوصف الصادق',
                hintText:
                    'الحالة، مدة الاستعمال، العيوب إن وجدت، وما يُسلّ مع الغرض…',
                alignLabelWithHint: true,
                errorText: _errors['desc'],
              ),
            ),
            const SizedBox(height: 12),

            const ShopSectionHeader('الحالة', icon: Icons.verified_rounded),
            Wrap(
              spacing: 8,
              children: [
                for (final c in ListingCondition.values)
                  ChoiceChip(
                    avatar: Icon(c.icon,
                        size: 16,
                        color: _condition == c
                            ? p.brandDeep
                            : p.inkSecondary),
                    label: Text(c.label),
                    selected: _condition == c,
                    onSelected: (_) {
                      ShopHaptics.select();
                      setState(() {
                        _condition = c;
                        if (c == ListingCondition.used) _qty = 1;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) =>
                        setState(() => _errors.remove('price')),
                    decoration: InputDecoration(
                      labelText: 'السعر (${ShopConstants.currency})',
                      errorText: _errors['price'],
                      prefixIcon:
                          const Icon(Icons.payments_outlined, size: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (_condition != ListingCondition.used)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الكمية', style: text.labelSmall),
                      const SizedBox(height: 6),
                      QuantityStepper(
                        value: _qty,
                        min: 1,
                        max: 99,
                        compact: true,
                        onChanged: (v) => setState(() => _qty = v),
                      ),
                    ],
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: p.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.looks_one_rounded,
                            size: 16, color: p.inkSecondary),
                        const SizedBox(width: 6),
                        Text('المستعمل قطعة واحدة',
                            style: text.labelSmall),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: InputDecoration(
                labelText: 'الفئة',
                errorText: _errors['category'],
                prefixIcon:
                    const Icon(Icons.category_outlined, size: 20),
              ),
              items: [
                for (final ShopCategory c in categories)
                  DropdownMenuItem(
                    value: c.id,
                    child: Row(
                      children: [
                        Icon(c.icon, size: 18, color: p.inkSecondary),
                        const SizedBox(width: 8),
                        Text(c.name),
                      ],
                    ),
                  ),
              ],
              onChanged: (v) => setState(() {
                _categoryId = v;
                _errors.remove('category');
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _wilaya,
              decoration: InputDecoration(
                labelText: 'الولاية (موقع تقريبي)',
                errorText: _errors['wilaya'],
                prefixIcon:
                    const Icon(Icons.location_on_outlined, size: 20),
              ),
              items: [
                for (final w in kWilayas)
                  DropdownMenuItem(value: w, child: Text(w)),
              ],
              onChanged: (v) => setState(() {
                _wilaya = v;
                _errors.remove('wilaya');
              }),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Text('مدة التجهيز قبل التسليم',
                    style: text.titleSmall!
                        .copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                QuantityStepper(
                  value: _handling,
                  min: 1,
                  max: 7,
                  compact: true,
                  semanticLabel: 'أيام التجهيز',
                  onChanged: (v) => setState(() => _handling = v),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: _acceptsOffers,
              onChanged: (v) {
                ShopHaptics.select();
                setState(() => _acceptsOffers = v);
              },
              title: Text('قبول عروض السعر', style: text.bodyMedium),
              subtitle: Text(
                'يظهر شارة «يقبل العروض» على إعلانك ليعرف المشترون '
                'أن السعر قابل للتفاوض.',
                style: text.labelSmall,
              ),
              secondary: Icon(Icons.handshake_rounded, color: p.coupon),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.infoSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: p.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'إعلان تجريبي محلي — يظهر فورًا في الماركت بليس '
                      'على هذا الجهاز، والشراء يمر بنفس سلة ودفع المتجر.',
                      style: text.labelSmall!.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ShopBusyButton(
              label: editing == null ? 'نشر الإعلان' : 'حفظ التعديلات',
              icon: Icons.publish_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
