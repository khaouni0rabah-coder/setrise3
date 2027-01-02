import 'package:flutter/material.dart';

import '../models/auction_models.dart';
import '../models/commerce_models.dart';
import '../models/market_models.dart';
import '../services/auction_service.dart';
import '../services/market_service.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import 'product_art.dart';
import 'shop_feedback.dart';

/// شيتات الصفقات: مزايدة، شراء فوري، إرسال عرض، رد مقابل، وإنشاء مزاد.
/// كلها تنفّذ على AuctionService مباشرة — لا نجاح مُختلق ولا أزرار ميتة.

abstract final class BidSheet {
  static Future<void> show(
    BuildContext context, {
    required AuctionService service,
    required String auctionId,
  }) =>
      ShopSheet.show<void>(
        context,
        child: _BidForm(service: service, auctionId: auctionId),
      );
}

class _BidForm extends StatefulWidget {
  const _BidForm({required this.service, required this.auctionId});

  final AuctionService service;
  final String auctionId;

  @override
  State<_BidForm> createState() => _BidFormState();
}

class _BidFormState extends State<_BidForm> {
  final _amount = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    final a = widget.service.byId(widget.auctionId);
    if (a != null) _amount.text = a.minNextBid.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? get _parsed =>
      double.tryParse(_amount.text.trim().replaceAll(',', '.'));

  void _set(double v) {
    setState(() {
      _amount.text = v.toStringAsFixed(0);
      _error = null;
    });
  }

  void _submit() {
    final a = widget.service.byId(widget.auctionId);
    if (a == null) {
      Navigator.pop(context);
      return;
    }
    final v = _parsed;
    if (v == null || v <= 0) {
      setState(() => _error = 'أدخل مبلغًا صحيحًا');
      return;
    }
    final res = widget.service.placeBid(a.id, v);
    switch (res) {
      case BidResult.placed:
      case BidResult.placedExtended:
        ShopHaptics.confirm();
        Navigator.pop(context);
        ShopToast.show(
          context,
          res == BidResult.placedExtended
              ? 'مزايدتك مقبولة — ومُدّد المزاد دقيقتين ضد القنص'
              : 'مزايدتك مقبولة — أنت الأعلى الآن',
          tone: ShopToastTone.success,
        );
      case BidResult.tooLow:
        setState(() => _error =
            'أقل مزايدة مقبولة ${ShopFormat.price(a.minNextBid)}');
      case BidResult.ownListing:
        setState(() => _error = 'لا يمكنك المزايدة على غرضك');
      case BidResult.notLive:
        setState(() => _error = 'المزاد لم يعد جاريًا');
      case BidResult.notFound:
        Navigator.pop(context);
        ShopToast.show(context, 'المزاد غير موجود',
            tone: ShopToastTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.85;

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final a = widget.service.byId(widget.auctionId);
        if (a == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: ShopSheetHandle(),
          );
        }
        final min = a.minNextBid;
        final live = a.status == AuctionStatus.live;
        final inWindow = a.inAntiSnipeWindow(DateTime.now());

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxH),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShopSheetHandle(),
                const ShopSheetHeader('زايد على هذا الغرض'),
                Row(
                  children: [
                    ProductArtThumb(
                        icon: a.artIcon, seed: a.artSeed, size: 60, radius: 12),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall!
                                  .copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(
                            '${a.bids.isEmpty ? 'سعر البداية' : 'أعلى مزايدة'}: ${ShopFormat.price(a.currentPrice)}',
                            style: text.labelMedium!
                                .copyWith(color: p.priceColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.brandSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.gavel_rounded, size: 18, color: p.brandDeep),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'أقل مزايدة مقبولة الآن: ${ShopFormat.price(min)}',
                          style: text.labelMedium!.copyWith(
                              color: p.brandDeep,
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: Text('الحد الأدنى ${min.toStringAsFixed(0)}'),
                      onPressed: live ? () => _set(min) : null,
                    ),
                    ActionChip(
                      label: Text('+50'),
                      onPressed: live ? () => _set(min + 50) : null,
                    ),
                    ActionChip(
                      label: Text('+100'),
                      onPressed: live ? () => _set(min + 100) : null,
                    ),
                    ActionChip(
                      label: Text('+250'),
                      onPressed: live ? () => _set(min + 250) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _amount,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  enabled: live,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: InputDecoration(
                    labelText: 'مزايدتك (${ShopConstants.currency})',
                    errorText: _error,
                    prefixIcon: const Icon(Icons.gavel_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                AuctionRuleNoteInline(
                  text: 'مزايدة في آخر دقيقتين تمدّد المزاد دقيقتين تلقائيًا '
                      '(ضد القنص). المزايدون الآخرون في هذه النسخة افتراضيون.',
                  icon: Icons.more_time_rounded,
                ),
                const SizedBox(height: 8),
                const AuctionRuleNoteInline(
                  text: 'الفائز يدفع خلال 24 ساعة، وإلا ينتقل الغرض للمزايد '
                      'التالي. الدفع يمر عبر سلة ودفع المتجر نفسه.',
                  icon: Icons.verified_user_rounded,
                ),
                const SizedBox(height: 14),
                ShopBusyButton(
                  label: _parsed == null || _parsed! <= 0
                      ? 'زايد الآن'
                      : 'زايد بـ ${ShopFormat.price(_parsed!)}',
                  icon: Icons.gavel_rounded,
                  onPressed: live ? _submit : null,
                ),
                if (!live) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text('المزاد لم يعد جاريًا',
                        style: text.labelSmall!.copyWith(color: p.warning)),
                  ),
                ],
                if (inWindow && live) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'أنت داخل نافذة التمديد — مزايدتك ستمدّد الوقت.',
                      style: text.labelSmall!.copyWith(color: p.deal),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class AuctionRuleNoteInline extends StatelessWidget {
  const AuctionRuleNoteInline({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon ?? Icons.info_outline_rounded,
            size: 14, color: p.inkTertiary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: Theme.of(context)
                  .textTheme
                  .labelSmall!
                  .copyWith(height: 1.6)),
        ),
      ],
    );
  }
}

/// تأكيد الشراء الفوري — ينهي المزاد فورًا عند إتمام الدفع.
abstract final class BuyNowSheet {
  static Future<bool?> show(
    BuildContext context, {
    required Auction auction,
  }) =>
      ShopSheet.show<bool>(context, child: _BuyNowBody(auction: auction));
}

class _BuyNowBody extends StatelessWidget {
  const _BuyNowBody({required this.auction});

  final Auction auction;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final price = auction.buyNowPrice;
    if (price == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShopSheetHandle(),
          const ShopSheetHeader('شراء فوري'),
          Text(
            'تنهي المزاد فورًا وتشتري الغرض بهذا السعر دون انتظار انتهائه.',
            style: text.bodySmall!.copyWith(height: 1.6),
          ),
          const SizedBox(height: 14),
          ShopTotalRow('أعلى مزايدة حالية',
              ShopFormat.price(auction.currentPrice)),
          ShopTotalRow('سعر الشراء الفوري', ShopFormat.price(price),
              emphasis: true),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.infoSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const AuctionRuleNoteInline(
              text: 'سيُضاف الغرض إلى سلتك بسعر الشراء الفوري، ويكتمل البيع '
                  'فقط بعد تأكيد الطلب في شاشة الدفع.',
              icon: Icons.shopping_cart_checkout_rounded,
            ),
          ),
          const SizedBox(height: 14),
          ShopBusyButton(
            label: 'أضف للسلة وأكمل الدفع',
            icon: Icons.bolt_rounded,
            onPressed: () {
              ShopHaptics.select();
              Navigator.pop(context, true);
            },
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('أفضّل المزايدة'),
            ),
          ),
        ],
      ),
    );
  }
}

/// إرسال عرض سعر — مع اختيار الغرض إن لم يُمرّر.
abstract final class OfferSheet {
  static Future<void> show(
    BuildContext context, {
    required AuctionService service,
    required MarketService market,
    MarketListing? listing,
  }) =>
      ShopSheet.show<void>(
        context,
        child: _OfferForm(service: service, market: market, listing: listing),
      );
}

class _OfferForm extends StatefulWidget {
  const _OfferForm({
    required this.service,
    required this.market,
    this.listing,
  });

  final AuctionService service;
  final MarketService market;
  final MarketListing? listing;

  @override
  State<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends State<_OfferForm> {
  final _amount = TextEditingController();
  final _message = TextEditingController();
  MarketListing? _picked;
  String? _error;

  @override
  void initState() {
    super.initState();
    _picked = widget.listing;
    if (_picked != null) {
      _amount.text = (_picked!.price * 0.9).ceilToDouble().toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  double? get _parsed =>
      double.tryParse(_amount.text.trim().replaceAll(',', '.'));

  List<MarketListing> get _eligible {
    final myId = widget.market.mySellerProfile?.id;
    return widget.market
        .query()
        .where((l) => l.acceptsOffers && l.sellerId != myId)
        .toList();
  }

  void _submit() {
    final l = _picked;
    if (l == null) {
      setState(() => _error = 'اختر الغرض أولًا');
      return;
    }
    final v = _parsed;
    if (v == null || v <= 0) {
      setState(() => _error = 'أدخل مبلغًا صحيحًا');
      return;
    }
    final res = widget.service.sendOffer(
      listingId: l.id,
      amount: v,
      message: _message.text,
    );
    switch (res) {
      case OfferResult.sent:
        ShopHaptics.confirm();
        Navigator.pop(context);
        ShopToast.show(context, 'أُرسل عرضك — صلاحية الرد 48 ساعة',
            tone: ShopToastTone.success);
      case OfferResult.tooLow:
        setState(() => _error =
            'أقل عرض مقبول ${ShopFormat.price(l.price * AuctionConstants.minOfferRatio)}');
      case OfferResult.duplicate:
        setState(() => _error = 'لديك عرض نشط على هذا الغرض بالفعل');
      case OfferResult.ownListing:
        setState(() => _error = 'لا يمكنك إرسال عرض على غرضك');
      case OfferResult.notAllowed:
        setState(() => _error = 'هذا البائع لا يقبل العروض');
      case OfferResult.unavailable:
        setState(() => _error = 'الغرض لم يعد متاحًا');
      case OfferResult.notFound:
        setState(() => _error = 'الغرض غير موجود');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.88;
    final l = _picked;
    final eligible = _eligible;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShopSheetHandle(),
            const ShopSheetHeader('أرسل عرض سعر'),
            if (l == null) ...[
              if (eligible.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: AuctionRuleNoteInline(
                    text: 'لا توجد أغراض تقبل العروض حاليًا. جرّب لاحقًا أو '
                        'تصفح الماركت بليس.',
                    icon: Icons.search_off_rounded,
                  ),
                )
              else
                DropdownButtonFormField<String>(
                  value: null,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'اختر الغرض',
                    prefixIcon: Icon(Icons.sell_outlined, size: 20),
                  ),
                  items: [
                    for (final e in eligible)
                      DropdownMenuItem(
                        value: e.id,
                        child: Text(
                          '${e.title} · ${ShopFormat.price(e.price)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (id) {
                    final picked =
                        eligible.where((e) => e.id == id).toList();
                    setState(() {
                      _picked = picked.isEmpty ? null : picked.first;
                      _error = null;
                      if (_picked != null) {
                        _amount.text = (_picked!.price * 0.9)
                            .ceilToDouble()
                            .toStringAsFixed(0);
                      }
                    });
                  },
                ),
            ] else
              Row(
                children: [
                  ProductArtThumb(
                      icon: l.artIcon, seed: l.artSeed, size: 56, radius: 12),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall!
                                .copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('السعر المطلوب ${ShopFormat.price(l.price)}',
                            style: text.labelSmall!
                                .copyWith(color: p.priceColor)),
                      ],
                    ),
                  ),
                ],
              ),
            if (l != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final pct in [0.95, 0.90, 0.85, 0.80])
                    ActionChip(
                      label: Text(
                        '${((1 - pct) * 100).round()}%- · ${(l.price * pct).ceil()}',
                      ),
                      onPressed: () => setState(() {
                        _amount.text =
                            (l.price * pct).ceilToDouble().toStringAsFixed(0);
                        _error = null;
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: 'عرضك (${ShopConstants.currency})',
                errorText: _error,
                prefixIcon: const Icon(Icons.handshake_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _message,
              maxLines: 3,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'رسالة للبائع (اختياري)',
                hintText: 'متى تقدر تدفع؟ تستلم بنفسك؟ اذكر ما يقوّي عرضك.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 6),
            const AuctionRuleNoteInline(
              text: 'صلاحية العرض 48 ساعة. البائع يقبل، يرفض، أو يرد بعرض '
                  'مقابل — وعند القبول تدفع عبر السلة بنفس طرق الدفع.',
              icon: Icons.schedule_rounded,
            ),
            const SizedBox(height: 14),
            ShopBusyButton(
              label: 'إرسال العرض',
              icon: Icons.send_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// رد بعرض مقابل — للبائع على عرض وارد، وللمشتري على رد البائع.
abstract final class CounterOfferSheet {
  static Future<void> show(
    BuildContext context, {
    required AuctionService service,
    required Offer offer,
  }) =>
      ShopSheet.show<void>(
        context,
        child: _CounterForm(service: service, offer: offer),
      );
}

class _CounterForm extends StatefulWidget {
  const _CounterForm({required this.service, required this.offer});

  final AuctionService service;
  final Offer offer;

  @override
  State<_CounterForm> createState() => _CounterFormState();
}

class _CounterFormState extends State<_CounterForm> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    final o = widget.offer;
    final suggested = o.isIncoming
        ? ((o.amount + o.askingPrice) / 2).ceilToDouble()
        : (o.counterAmount ?? o.amount);
    _amount.text = suggested.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final v = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (v == null || v <= 0) {
      setState(() => _error = 'أدخل مبلغًا صحيحًا');
      return;
    }
    final err = widget.service
        .counterOffer(widget.offer.id, v, note: _note.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    ShopHaptics.confirm();
    Navigator.pop(context);
    ShopToast.show(context, 'أُرسل عرضك المقابل',
        tone: ShopToastTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final o = widget.offer;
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
            const ShopSheetHeader('رد بعرض مقابل'),
            Text(o.listingTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall),
            const SizedBox(height: 12),
            ShopTotalRow('السعر المطلوب', ShopFormat.price(o.askingPrice)),
            ShopTotalRow(
                o.isIncoming ? 'عرض المشتري' : 'عرضك السابق',
                ShopFormat.price(o.amount)),
            if (o.counterAmount != null)
              ShopTotalRow('آخر عرض مقابل',
                  ShopFormat.price(o.counterAmount!),
                  color: p.coupon),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: 'سعرك المقابل (${ShopConstants.currency})',
                errorText: _error,
                prefixIcon: const Icon(Icons.swap_horiz_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 2,
              maxLength: 160,
              decoration: const InputDecoration(
                labelText: 'سبب/شرط (اختياري)',
                hintText: 'مثال: هذا آخر سعر، التسليم يد بيد.',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 6),
            AuctionRuleNoteInline(
              text: o.isIncoming
                  ? 'يجب ألا يقل ردك عن عرض المشتري. المشترون الافتراضيون '
                      'يردون خلال لحظات في هذه النسخة التجريبية.'
                  : 'يجب ألا يفوق ردك عرضك السابق.',
              icon: Icons.rule_rounded,
            ),
            const SizedBox(height: 14),
            ShopBusyButton(
              label: 'إرسال الرد المقابل',
              icon: Icons.swap_horiz_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// إنشاء مزاد على أحد إعلاناتي النشطة.
abstract final class CreateAuctionSheet {
  static Future<void> show(
    BuildContext context, {
    required AuctionService service,
    required MarketService market,
  }) =>
      ShopSheet.show<void>(
        context,
        child: _CreateAuctionForm(service: service, market: market),
      );
}

class _CreateAuctionForm extends StatefulWidget {
  const _CreateAuctionForm({required this.service, required this.market});

  final AuctionService service;
  final MarketService market;

  @override
  State<_CreateAuctionForm> createState() => _CreateAuctionFormState();
}

class _CreateAuctionFormState extends State<_CreateAuctionForm> {
  final _start = TextEditingController();
  final _buyNow = TextEditingController();
  MarketListing? _picked;
  int _hours = 72;
  bool _withBuyNow = false;
  String? _error;

  @override
  void dispose() {
    _start.dispose();
    _buyNow.dispose();
    super.dispose();
  }

  List<MarketListing> get _eligible {
    final me = widget.market.mySellerProfile;
    if (me == null) return const [];
    return widget.market
        .myListings(me.id)
        .where((l) => l.isActive && !widget.service.hasLiveAuctionFor(l.id))
        .toList();
  }

  void _submit() {
    final l = _picked;
    if (l == null) {
      setState(() => _error = 'اختر إعلانًا');
      return;
    }
    final start = double.tryParse(_start.text.trim().replaceAll(',', '.'));
    if (start == null || start <= 0) {
      setState(() => _error = 'أدخل سعر بداية صحيحًا');
      return;
    }
    double? buyNow;
    if (_withBuyNow) {
      buyNow = double.tryParse(_buyNow.text.trim().replaceAll(',', '.'));
      if (buyNow == null || buyNow <= start) {
        setState(() => _error = 'سعر الشراء الفوري يجب أن يفوق سعر البداية');
        return;
      }
    }
    final err = widget.service.createAuction(
      listingId: l.id,
      startPrice: start,
      hours: _hours,
      buyNowPrice: buyNow,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    ShopHaptics.milestone();
    Navigator.pop(context);
    ShopToast.show(context, 'مزادك بدأ الآن — شاركه ليصل للمزايدات',
        tone: ShopToastTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.9;
    final eligible = _eligible;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShopSheetHandle(),
            const ShopSheetHeader('أنشئ مزادًا'),
            if (eligible.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: AuctionRuleNoteInline(
                  text: 'لا يوجد إعلان نشط بلا مزاد. انشر إعلانًا أولًا من '
                      'لوحة البائع، أو انتظر انتهاء مزاد قائم.',
                  icon: Icons.info_outline_rounded,
                ),
              )
            else ...[
              DropdownButtonFormField<String>(
                value: _picked?.id,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'الإعلان',
                  prefixIcon: Icon(Icons.sell_outlined, size: 20),
                ),
                items: [
                  for (final l in eligible)
                    DropdownMenuItem(
                      value: l.id,
                      child: Text(
                        '${l.title} · ${ShopFormat.price(l.price)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (id) {
                  final hits = eligible.where((e) => e.id == id).toList();
                  setState(() {
                    _picked = hits.isEmpty ? null : hits.first;
                    _error = null;
                    if (_picked != null) {
                      _start.text = (_picked!.price * 0.6)
                          .ceilToDouble()
                          .toStringAsFixed(0);
                      _buyNow.text =
                          (_picked!.price * 1.1).ceilToDouble().toStringAsFixed(0);
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _start,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() => _error = null),
                decoration: InputDecoration(
                  labelText: 'سعر البداية (${ShopConstants.currency})',
                  prefixIcon: const Icon(Icons.play_arrow_rounded, size: 20),
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 14),
              Text('مدة المزاد',
                  style: text.titleSmall!
                      .copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 24, label: Text('يوم')),
                    ButtonSegment(value: 72, label: Text('3 أيام')),
                    ButtonSegment(value: 168, label: Text('7 أيام')),
                  ],
                  selected: {_hours},
                  onSelectionChanged: (s) {
                    ShopHaptics.select();
                    setState(() => _hours = s.first);
                  },
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                value: _withBuyNow,
                onChanged: (v) {
                  ShopHaptics.select();
                  setState(() => _withBuyNow = v);
                },
                title: Text('تفعيل الشراء الفوري', style: text.bodyMedium),
                subtitle: Text(
                  'المشتري يقدر ينهي المزاد فورًا بهذا السعر',
                  style: text.labelSmall,
                ),
                secondary: Icon(Icons.bolt_rounded, color: p.trust),
                contentPadding: EdgeInsets.zero,
              ),
              if (_withBuyNow)
                TextField(
                  controller: _buyNow,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'سعر الشراء الفوري (${ShopConstants.currency})',
                    prefixIcon: const Icon(Icons.bolt_rounded, size: 20),
                  ),
                ),
              const SizedBox(height: 12),
              const AuctionRuleNoteInline(
                text: 'أقل زيادة 3% أو 5 (أيهما أكبر). مزايدة آخر دقيقتين '
                    'تمدّد المزاد دقيقتين. لا يمكن الإلغاء بعد أول مزايدة.',
                icon: Icons.gavel_rounded,
              ),
              const SizedBox(height: 14),
              ShopBusyButton(
                label: 'ابدأ المزاد الآن',
                icon: Icons.rocket_launch_rounded,
                onPressed: _submit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
