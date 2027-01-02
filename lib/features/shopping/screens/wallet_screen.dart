import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../models/wallet_models.dart';
import '../shop_scope.dart';
import '../theme/shop_palette.dart';
import '../widgets/shop_feedback.dart';
import '../widgets/topup_sheet.dart';
import '../widgets/wallet_widgets.dart';
import '../widgets/withdraw_sheet.dart';
import 'orders_screen.dart';
import '../theme/shop_motion.dart';

/// المحفظة: رصيد حي بعدّاد، شحن/سحب، قسم أرباح البائع (صافي/عمولة/
/// قابل للسحب)، إحصاءات، وكشف حركات مفلتر ومجمّع باليوم مع تفاصيل لكل حركة.
enum _StatementFilter { all, incoming, outgoing, topup, payment, earning, withdrawal, refund }

extension _StatementFilterX on _StatementFilter {
  String get label => switch (this) {
        _StatementFilter.all => 'الكل',
        _StatementFilter.incoming => 'داخل',
        _StatementFilter.outgoing => 'خارج',
        _StatementFilter.topup => 'شحن',
        _StatementFilter.payment => 'دفع',
        _StatementFilter.earning => 'أرباح',
        _StatementFilter.withdrawal => 'سحب',
        _StatementFilter.refund => 'استرداد',
      };

  bool matches(WalletTxn t) => switch (this) {
        _StatementFilter.all => true,
        _StatementFilter.incoming => t.isIncoming,
        _StatementFilter.outgoing => !t.isIncoming,
        _StatementFilter.topup => t.kind == WalletTxnKind.topup,
        _StatementFilter.payment => t.kind == WalletTxnKind.payment,
        _StatementFilter.earning => t.kind == WalletTxnKind.earning,
        _StatementFilter.withdrawal => t.kind == WalletTxnKind.withdrawal,
        _StatementFilter.refund => t.kind == WalletTxnKind.refund,
      };
}

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  _StatementFilter _filter = _StatementFilter.all;

  String _dayLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    if (day == today) return 'اليوم';
    if (today.difference(day).inDays == 1) return 'أمس';
    return ShopFormat.date(d);
  }

  void _openTxn(WalletTxn txn) {
    final s = ShopScope.of(context);
    ShopSheet.show(
      context,
      child: Builder(
        builder: (context) {
          final p = context.shop;
          final text = Theme.of(context).textTheme;
          final (color, soft) = walletKindColors(p, txn.kind);
          final sign = txn.isIncoming ? '+' : '−';

          Widget row(String label, String value, {Color? valueColor}) =>
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(label, style: text.bodySmall)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(value,
                          textAlign: TextAlign.end,
                          style: text.bodyMedium!.copyWith(
                              fontWeight: FontWeight.w700,
                              color: valueColor ?? p.ink)),
                    ),
                  ],
                ),
              );

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShopSheetHandle(),
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration:
                        BoxDecoration(color: soft, shape: BoxShape.circle),
                    child: Icon(txn.kind.icon, size: 30, color: color),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(txn.kind.label,
                      style: text.labelMedium!.copyWith(color: color)),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    '$sign${ShopFormat.price(txn.amount.abs())}',
                    style: text.headlineMedium!.copyWith(
                      color: txn.isIncoming ? p.successDeep : p.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(txn.title,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      row('التاريخ', ShopFormat.date(txn.createdAt)),
                      row('الرصيد بعد الحركة',
                          ShopFormat.price(txn.balanceAfter)),
                      if (txn.methodLabel != null)
                        row('الوسيلة', txn.methodLabel!),
                      if (txn.gross != null) ...[
                        row('إجمالي البيع', ShopFormat.price(txn.gross!)),
                        row('عمولة المنصة (5%)',
                            '- ${ShopFormat.price(txn.commission ?? 0)}',
                            valueColor: p.deal),
                        row('صافي أرباحك', ShopFormat.price(txn.amount),
                            valueColor: p.successDeep),
                      ],
                      if (txn.referenceId != null)
                        row('مرجع الطلب', txn.referenceId!),
                      row('الحالة', 'مكتمل (تجريبي)',
                          valueColor: p.successDeep),
                    ],
                  ),
                ),
                if (txn.note != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 15, color: p.info),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(txn.note!,
                            style:
                                text.labelSmall!.copyWith(height: 1.6)),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                if (txn.referenceId != null &&
                    txn.referenceId!.startsWith('SR-')) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        ShopMotion.route(OrdersScreen(
                            highlightOrderId: txn.referenceId)),
                      );
                    },
                    icon: const Icon(Icons.receipt_long_rounded, size: 18),
                    label: const Text('عرض الطلب المرتبط'),
                  ),
                  const SizedBox(height: 10),
                ],
                ShopBusyButton(
                  label: 'إغلاق',
                  icon: Icons.check_rounded,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          );
        },
      ),
    );
    // s unused beyond scope access pattern; keep service read for parity.
    assert(s.wallet.balance >= 0);
  }

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: Listenable.merge([s.wallet, s.market]),
      builder: (context, _) {
        final wallet = s.wallet;
        final filtered =
            wallet.txns.where(_filter.matches).toList();

        // تجميع باليوم: صفوف رأس + حركات.
        final rows = <Object>[];
        String? lastDay;
        for (final t in filtered) {
          final day = _dayLabel(t.createdAt);
          if (day != lastDay) {
            rows.add(day);
            lastDay = day;
          }
          rows.add(t);
        }

        return Scaffold(
          appBar: AppBar(title: const Text('المحفظة')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              WalletBalanceCard(
                balance: wallet.balance,
                onTopup: () =>
                    TopupSheet.show(context, wallet: wallet),
                onWithdraw: () =>
                    WithdrawSheet.show(context, wallet: wallet),
                withdrawEnabled:
                    wallet.isSeller && wallet.withdrawable > 0,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  WalletStatMini(
                    icon: Icons.add_card_rounded,
                    label: 'إجمالي الشحن',
                    value: ShopFormat.compact(
                        wallet.lifetimeTopup.round()),
                    color: p.trust,
                    soft: p.trustSoft,
                  ),
                  const SizedBox(width: 8),
                  WalletStatMini(
                    icon: Icons.shopping_bag_rounded,
                    label: 'إجمالي الإنفاق',
                    value: ShopFormat.compact(
                        wallet.lifetimeSpent.round()),
                    color: p.deal,
                    soft: p.dealSoft,
                  ),
                  const SizedBox(width: 8),
                  WalletStatMini(
                    icon: Icons.trending_up_rounded,
                    label: 'صافي الأرباح',
                    value: ShopFormat.compact(
                        wallet.lifetimeEarnings.round()),
                    color: p.successDeep,
                    soft: p.successSoft,
                  ),
                ],
              ),
              if (wallet.isSeller) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: p.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.storefront_rounded,
                              size: 18, color: p.brand),
                          const SizedBox(width: 8),
                          Text('أرباح البائع',
                              style: text.titleSmall!.copyWith(
                                  fontWeight: FontWeight.w800)),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: wallet.withdrawable > 0
                                ? () => WithdrawSheet.show(context,
                                    wallet: wallet)
                                : null,
                            icon: const Icon(
                                Icons.account_balance_rounded,
                                size: 16),
                            label: const Text('سحب'),
                          ),
                        ],
                      ),
                      ShopTotalRow('القابل للسحب',
                          ShopFormat.price(wallet.withdrawable),
                          color: p.successDeep),
                      ShopTotalRow('عمولة المنصة المخصومة',
                          ShopFormat.price(wallet.lifetimeCommission),
                          color: p.deal),
                      ShopTotalRow('مسحوب سابقًا',
                          ShopFormat.price(wallet.lifetimeWithdrawn)),
                      const SizedBox(height: 4),
                      Text(
                        'تُسوّى أرباح إعلاناتك عند تأكيد الطلب (تجريبي)، '
                        'وتُخصم عمولة 5% قبل القيد. إلغاء الطلب يعكس التسوية.',
                        style:
                            text.labelSmall!.copyWith(height: 1.6),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              const ShopSectionHeader('كشف الحركات',
                  icon: Icons.receipt_long_rounded),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final f in _StatementFilter.values) ...[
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
              const SizedBox(height: 6),
              if (filtered.isEmpty)
                ShopEmptyState(
                  icon: Icons.manage_search_rounded,
                  title: 'لا حركات بهذا الفلتر',
                  message: _filter == _StatementFilter.all
                      ? 'اشحن محفظتك أو اشترِ لتظهر الحركات هنا.'
                      : 'جرّب فلترًا آخر أو اعرض الكل.',
                  actionLabel: _filter == _StatementFilter.all
                      ? 'شحن الرصيد'
                      : 'عرض الكل',
                  onAction: _filter == _StatementFilter.all
                      ? () => TopupSheet.show(context, wallet: wallet)
                      : () => setState(
                          () => _filter = _StatementFilter.all),
                )
              else
                for (final row in rows)
                  if (row is String)
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 4),
                      child: Text(row,
                          style: text.labelMedium!.copyWith(
                              color: p.inkTertiary,
                              fontWeight: FontWeight.w800)),
                    )
                  else
                    WalletTxnTile(
                      txn: row as WalletTxn,
                      onTap: () => _openTxn(row),
                    ),
            ],
          ),
        );
      },
    );
  }
}
