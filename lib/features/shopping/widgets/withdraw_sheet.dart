import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../models/wallet_models.dart';
import '../services/wallet_service.dart';
import '../theme/shop_palette.dart';
import 'shop_feedback.dart';

/// سحب أرباح البائع — محدود بالقابل للسحب (أرباح غير مسحوبة ∩ الرصيد)،
/// حد أدنى معلن، رسوم مجانية تجريبية، ووسيلة محلية (بريدي موب / CCP).
abstract final class WithdrawSheet {
  static void show(BuildContext context, {required WalletService wallet}) {
    ShopSheet.show(context, child: _WithdrawForm(wallet: wallet));
  }
}

class _WithdrawForm extends StatefulWidget {
  const _WithdrawForm({required this.wallet});

  final WalletService wallet;

  @override
  State<_WithdrawForm> createState() => _WithdrawFormState();
}

class _WithdrawFormState extends State<_WithdrawForm> {
  final _amount = TextEditingController();
  String _method = 'بريدي موب (تجريبي)';
  String? _error;
  bool _busy = false;

  static const _methods = ['بريدي موب (تجريبي)', 'تحويل CCP (تجريبي)'];

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? get _parsed =>
      double.tryParse(_amount.text.trim().replaceAll(',', '.'));

  Future<void> _submit() async {
    final value = _parsed;
    if (value == null || value <= 0) {
      setState(() => _error = 'أدخل مبلغًا صحيحًا');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final res = widget.wallet.withdraw(value, methodLabel: _method);
    switch (res) {
      case WithdrawResult.success:
        ShopHaptics.confirm();
        Navigator.pop(context);
        ShopToast.show(
          context,
          'سُجّل سحب ${ShopFormat.price(value)} (تجريبي) — وصل كشفك فورًا',
          tone: ShopToastTone.success,
        );
      case WithdrawResult.notSeller:
        setState(() {
          _busy = false;
          _error = 'السحب متاح لحساب البائع فقط — فعّله من حسابي';
        });
      case WithdrawResult.belowMin:
        setState(() {
          _busy = false;
          _error =
              'الحد الأدنى للسحب ${ShopFormat.price(WalletConstants.minWithdraw)}';
        });
      case WithdrawResult.exceedsAvailable:
        setState(() {
          _busy = false;
          _error =
              'المبلغ يفوق القابل للسحب (${ShopFormat.price(widget.wallet.withdrawable)})';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final available = widget.wallet.withdrawable;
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
            const ShopSheetHeader('سحب أرباح البائع'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.successSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.savings_rounded,
                      size: 22, color: p.successDeep),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('القابل للسحب الآن',
                            style: text.labelSmall!
                                .copyWith(color: p.successDeep)),
                        Text(ShopFormat.price(available),
                            style: text.titleMedium!.copyWith(
                                color: p.successDeep,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: available <= 0
                        ? null
                        : () => setState(() {
                              _amount.text =
                                  available.toStringAsFixed(0);
                              _error = null;
                            }),
                    child: const Text('كامل المبلغ'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'القابل للسحب = أرباحك غير المسحوبة، محدودًا برصيدك الفعلي. '
              'الحد الأدنى ${ShopFormat.price(WalletConstants.minWithdraw)} · الرسوم مجانًا (تجريبي).',
              style: text.labelSmall!.copyWith(height: 1.6),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: 'مبلغ السحب (${ShopConstants.currency})',
                errorText: _error,
                prefixIcon:
                    const Icon(Icons.account_balance_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            Text('وجهة التحويل',
                style: text.titleSmall!
                    .copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in _methods)
                  ChoiceChip(
                    avatar: Icon(
                      m.contains('CCP')
                          ? Icons.mark_email_read_rounded
                          : Icons.smartphone_rounded,
                      size: 16,
                      color: _method == m
                          ? p.brandDeep
                          : p.inkSecondary,
                    ),
                    label: Text(m),
                    selected: _method == m,
                    onSelected: (_) {
                      ShopHaptics.select();
                      setState(() => _method = m);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.warningSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.science_outlined,
                      size: 16, color: p.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'تحويل تجريبي محلي — لا مال حقيقي ولا تحويل فعلي؛ '
                      'يُخصم من رصيدك ويُقيّد في الكشف فورًا.',
                      style:
                          text.labelSmall!.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ShopBusyButton(
              label: 'تأكيد السحب',
              icon: Icons.account_balance_rounded,
              busy: _busy,
              onPressed: available <= 0 ? null : _submit,
            ),
            if (available <= 0) ...[
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'لا أرباح قابلة للسحب بعد — بِع إعلانًا لتظهر أرباحك هنا.',
                  style: text.labelSmall!
                      .copyWith(color: p.inkTertiary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
