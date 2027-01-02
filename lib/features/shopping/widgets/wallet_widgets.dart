import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../models/wallet_models.dart';
import '../services/wallet_service.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import 'shop_feedback.dart';

/// لغة بصرية موحّدة للمحفظة: بطاقة رصيد بعدّاد متحرك، بلاطة حركة،
/// وشيت تفاصيل الحركة مع تفصيل العمولة ومرجع الطلب.

(Color, Color) walletKindColors(ShopPalette p, WalletTxnKind kind) =>
    switch (kind) {
      WalletTxnKind.topup => (p.trust, p.trustSoft),
      WalletTxnKind.payment => (p.deal, p.dealSoft),
      WalletTxnKind.refund => (p.successDeep, p.successSoft),
      WalletTxnKind.earning => (p.successDeep, p.successSoft),
      WalletTxnKind.withdrawal => (p.warning, p.warningSoft),
      WalletTxnKind.adjustment => (p.info, p.infoSoft),
    };

class WalletBalanceCard extends StatelessWidget {
  const WalletBalanceCard({
    super.key,
    required this.balance,
    required this.onTopup,
    required this.onWithdraw,
    required this.withdrawEnabled,
  });

  final double balance;
  final VoidCallback onTopup;
  final VoidCallback onWithdraw;
  final bool withdrawEnabled;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: p.trustGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: p.trust.withOpacity(0.30),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded,
                  size: 20, color: Colors.white.withOpacity(0.9)),
              const SizedBox(width: 8),
              Text('محفظة SetRise',
                  style: text.labelMedium!
                      .copyWith(color: Colors.white.withOpacity(0.9))),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.science_outlined,
                        size: 12, color: Colors.white),
                    const SizedBox(width: 4),
                    Text('تجريبي محلي',
                        style: text.labelSmall!
                            .copyWith(color: Colors.white, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('الرصيد المتاح',
              style: text.labelSmall!
                  .copyWith(color: Colors.white.withOpacity(0.8))),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: balance),
            duration: ShopMotion.d(context, ShopMotion.emphasis),
            curve: ShopMotion.enter,
            builder: (context, v, _) => Text(
              ShopFormat.price(v),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.displaySmall!.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: 'شحن الرصيد',
                  child: ExcludeSemantics(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        ShopHaptics.select();
                        onTopup();
                      },
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_rounded,
                                size: 20, color: p.trust),
                            const SizedBox(width: 6),
                            Text('شحن',
                                style: text.labelLarge!
                                    .copyWith(color: p.trust)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  button: true,
                  enabled: withdrawEnabled,
                  label: 'سحب الأرباح',
                  child: ExcludeSemantics(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: withdrawEnabled
                          ? () {
                              ShopHaptics.select();
                              onWithdraw();
                            }
                          : null,
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.white
                              .withOpacity(withdrawEnabled ? 0.16 : 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color:
                                  Colors.white.withOpacity(0.4)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.account_balance_rounded,
                                size: 18,
                                color: Colors.white.withOpacity(
                                    withdrawEnabled ? 1 : 0.5)),
                            const SizedBox(width: 6),
                            Text('سحب',
                                style: text.labelLarge!.copyWith(
                                    color: Colors.white.withOpacity(
                                        withdrawEnabled ? 1 : 0.5))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WalletStatMini extends StatelessWidget {
  const WalletStatMini({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.soft,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 5),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelLarge!.copyWith(color: color),
            ),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelSmall!.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class WalletTxnTile extends StatelessWidget {
  const WalletTxnTile({super.key, required this.txn, required this.onTap});

  final WalletTxn txn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final (color, soft) = walletKindColors(p, txn.kind);
    final sign = txn.isIncoming ? '+' : '−';
    final amountColor = txn.isIncoming ? p.successDeep : p.ink;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
              child: Icon(txn.kind.icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(txn.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium!
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    '${ShopFormat.relative(txn.createdAt)}'
                    '${txn.methodLabel != null ? ' · ${txn.methodLabel}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign${ShopFormat.price(txn.amount.abs())}',
                  style: text.labelLarge!.copyWith(color: amountColor),
                ),
                const SizedBox(height: 2),
                Text(
                  'الرصيد ${ShopFormat.price(txn.balanceAfter)}',
                  style: text.labelSmall!
                      .copyWith(color: p.inkTertiary, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class TxnDetailSheet {
  static void show(BuildContext context,
      {required WalletTxn txn, required WalletService wallet}) {
    ShopSheet.show(context, child: _TxnDetailBody(txn: txn));
  }
}

class _TxnDetailBody extends StatelessWidget {
  const _TxnDetailBody({required this.txn});

  final WalletTxn txn;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final (color, soft) = walletKindColors(p, txn.kind);
    final sign = txn.isIncoming ? '+' : '−';

    Widget row(String label, String value, {Color? valueColor}) => Padding(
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
              decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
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
                row('الرصيد بعد الحركة', ShopFormat.price(txn.balanceAfter)),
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
                row('الحالة', 'مكتمل (تجريبي)', valueColor: p.successDeep),
              ],
            ),
          ),
          if (txn.note != null) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 15, color: p.info),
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
          ShopBusyButton(
            label: 'إغلاق',
            icon: Icons.check_rounded,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
