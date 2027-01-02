import 'package:flutter/material.dart';

import '../models/auction_models.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/auction_widgets.dart';
import '../widgets/deal_sheets.dart';
import '../widgets/shop_feedback.dart';
import 'auction_detail_screen.dart';
import 'role_gate_screen.dart';

/// سوق المزادات: تصفح/بحث/فلترة/فرز حية، تنبيهات المزايدة، وإنشاء
/// مزاد للبائع. العدّادات تتحدث من clock منفصل بلا إعادة بناء القائمة.
class AuctionsScreen extends StatefulWidget {
  const AuctionsScreen({super.key});

  @override
  State<AuctionsScreen> createState() => _AuctionsScreenState();
}

class _AuctionsScreenState extends State<AuctionsScreen> {
  late final ShopServices _s;
  final _search = TextEditingController();
  AuctionFilter _filter = AuctionFilter.live;
  AuctionSort _sort = AuctionSort.endingSoon;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _s = ShopScope.of(context);
    _s.auction.alert.addListener(_onAlert);
  }

  @override
  void dispose() {
    if (_started) _s.auction.alert.removeListener(_onAlert);
    _search.dispose();
    super.dispose();
  }

  void _onAlert() {
    final a = _s.auction.alert.value;
    if (a == null || !mounted) return;
    _s.auction.alert.value = null;
    final tone = switch (a.kind) {
      AuctionAlertKind.outbid => ShopToastTone.warning,
      AuctionAlertKind.won => ShopToastTone.success,
      AuctionAlertKind.extended => ShopToastTone.neutral,
      AuctionAlertKind.lost => ShopToastTone.danger,
      AuctionAlertKind.offerAccepted => ShopToastTone.success,
      AuctionAlertKind.offerCountered => ShopToastTone.warning,
    };
    ShopToast.show(
      context,
      '${a.title} — ${a.message}',
      tone: tone,
      duration: const Duration(seconds: 5),
      actionLabel: a.auctionId != null ? 'افتح المزاد' : null,
      onAction: a.auctionId == null
          ? null
          : () => Navigator.push(
                context,
                ShopMotion.route(
                    AuctionDetailScreen(auctionId: a.auctionId!)),
              ),
    );
  }

  void _open(String id) {
    Navigator.push(
      context,
      ShopMotion.route(AuctionDetailScreen(auctionId: id)),
    );
  }

  Future<void> _createAuction() async {
    if (!_s.market.isSellerEnabled) {
      final ok = await Navigator.push<bool>(
        context,
        ShopMotion.route(const RoleGateScreen(setupOnly: true),
            fullscreenDialog: true),
      );
      if (ok != true || !mounted) return;
    }
    if (!mounted) return;
    await CreateAuctionSheet.show(context,
        service: _s.auction, market: _s.market);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([_s.auction, _s.market]),
      builder: (context, _) {
        final results = _s.auction.query(
          filter: _filter,
          sort: _sort,
          search: _search.text,
        );
        final live = _s.auction.liveCount;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('المزادات'),
                Text('$live مزاد جارٍ الآن', style: text.labelSmall),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: _createAuction,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('مزاد جديد'),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'ابحث في المزادات…',
                      isDense: true,
                      prefixIcon: const Icon(Icons.search_rounded, size: 22),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'مسح البحث',
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _search.clear();
                                setState(() {});
                              },
                            ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final f in AuctionFilter.values) ...[
                        ChoiceChip(
                          label: Text(f.label),
                          selected: _filter == f,
                          onSelected: (_) {
                            ShopHaptics.select();
                            setState(() => _filter = f);
                          },
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  child: Row(
                    children: [
                      PopupMenuButton<AuctionSort>(
                        tooltip: 'ترتيب المزادات',
                        onSelected: (v) => setState(() => _sort = v),
                        itemBuilder: (_) => [
                          for (final s in AuctionSort.values)
                            PopupMenuItem(
                              value: s,
                              child: Row(
                                children: [
                                  Icon(s.icon,
                                      size: 16,
                                      color: s == _sort
                                          ? p.brand
                                          : p.inkSecondary),
                                  const SizedBox(width: 8),
                                  Text(s.label),
                                  const Spacer(),
                                  if (s == _sort)
                                    Icon(Icons.check_rounded,
                                        size: 15, color: p.brand),
                                ],
                              ),
                            ),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.outline),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_sort.icon, size: 15, color: p.brand),
                              const SizedBox(width: 6),
                              Text(_sort.label,
                                  style: text.labelMedium!
                                      .copyWith(color: p.ink)),
                              Icon(Icons.arrow_drop_down_rounded,
                                  size: 17, color: p.inkTertiary),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text('${results.length} مزاد', style: text.labelSmall),
                    ],
                  ),
                ),
                Expanded(
                  child: results.isEmpty
                      ? ShopEmptyState(
                          icon: Icons.gavel_rounded,
                          title: _filter == AuctionFilter.mine
                              ? 'لا مزادات لك بعد'
                              : _filter == AuctionFilter.myBids
                                  ? 'لم تزايد بعد'
                                  : 'لا مزادات مطابقة',
                          message: _filter == AuctionFilter.mine
                              ? 'حوّل أحد إعلاناتك النشطة إلى مزاد وحدد سعر البداية والمدة.'
                              : _filter == AuctionFilter.myBids
                                  ? 'زايد على أي غرض لتتابعه هنا وتعرف فورًا إن تجاوزوك.'
                                  : 'جرّب فلترًا آخر أو امسح البحث.',
                          actionLabel: _filter == AuctionFilter.mine
                              ? 'أنشئ مزادًا'
                              : _filter == AuctionFilter.myBids
                                  ? 'تصفح المزادات الجارية'
                                  : 'عرض الكل',
                          onAction: _filter == AuctionFilter.mine
                              ? _createAuction
                              : () => setState(
                                    () {
                                      _filter = _filter == AuctionFilter.myBids
                                          ? AuctionFilter.live
                                          : AuctionFilter.all;
                                      _search.clear();
                                    },
                                  ),
                        )
                      : ListView.builder(
                          padding:
                              const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: results.length + 1,
                          itemBuilder: (context, i) {
                            if (i == results.length) {
                              return const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: AuctionRuleNote(
                                  text: 'نسخة تجريبية محلية: المزايدون الآخرون '
                                      'افتراضيون، والدفع يمر عبر سلة المتجر '
                                      'نفسها — لا مال حقيقي.',
                                  icon: Icons.science_outlined,
                                ),
                              );
                            }
                            final a = results[i];
                            return AuctionEnter(
                              child: AuctionCard(
                                key: ValueKey(a.id),
                                auction: a,
                                clock: _s.auction.clock,
                                onTap: () => _open(a.id),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
