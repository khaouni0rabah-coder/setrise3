import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../models/wallet_models.dart';
import '../services/wallet_service.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import 'shop_feedback.dart';

/// شحن المحفظة — تجريبي محلي معلن بصدق: مبلغ جاهز أو مخصص،
/// وسيلة محلية (CIB/الذهبية أو CCP)، تحقق حقول، وحالة تنفيذ صادقة.
abstract final class TopupSheet {
  static void show(BuildContext context, {required WalletService wallet}) {
    ShopSheet.show(context, child: _TopupForm(wallet: wallet));
  }
}

class _TopupForm extends StatefulWidget {
  const _TopupForm({required this.wallet});

  final WalletService wallet;

  @override
  State<_TopupForm> createState() => _TopupFormState();
}

class _TopupFormState extends State<_TopupForm> {
  final _amount = TextEditingController();
  double? _preset = 200;
  String _method = 'بطاقة CIB / الذهبية (تجريبي)';
  String? _error;
  bool _busy = false;

  static const _methods = [
    'بطاقة CIB / الذهبية (تجريبي)',
    'تحويل بريدي CCP (تجريبي)',
  ];

  @override
  void initState() {
    super.initState();
    _amount.text = '200';
  }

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
    if (value < WalletConstants.minTopup) {
      setState(() => _error =
          'الحد الأدنى للشحن ${ShopFormat.price(WalletConstants.minTopup)}');
      return;
    }
    if (value > WalletConstants.maxTopup) {
      setState(() => _error =
          'الحد الأقصى للشحنة ${ShopFormat.price(WalletConstants.maxTopup)}');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    final res = widget.wallet.topUp(value, methodLabel: _method);
    if (res == TopupResult.success) {
      ShopHaptics.confirm();
      Navigator.pop(context);
      ShopToast.show(
        context,
        'تم شحن ${ShopFormat.price(value)} إلى محفظتك (تجريبي)',
        tone: ShopToastTone.success,
      );
    } else {
      setState(() {
        _busy = false;
        _error = 'تعذر الشحن — تحقق من المبلغ وحاول مجددًا';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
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
            const ShopSheetHeader('شحن المحفظة'),
            Text(
              'الرصيد الحالي: ${ShopFormat.price(widget.wallet.balance)}',
              style: text.labelMedium!.copyWith(color: p.trust),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in WalletConstants.topupPresets)
                  ChoiceChip(
                    label: Text(ShopFormat.price(v)),
                    selected: _preset == v,
                    onSelected: (_) {
                      ShopHaptics.select();
                      setState(() {
                        _preset = v;
                        _amount.text = v.toStringAsFixed(0);
                        _error = null;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {
                _preset = null;
                _error = null;
              }),
              decoration: InputDecoration(
                labelText: 'مبلغ مخصص (${ShopConstants.currency})',
                errorText: _error,
                helperText:
                    'من ${ShopFormat.price(WalletConstants.minTopup)} إلى ${ShopFormat.price(WalletConstants.maxTopup)}',
                prefixIcon: const Icon(Icons.payments_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            Text('وسيلة الشحن',
                style: text.titleSmall!
                    .copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final m in _methods)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    ShopHaptics.select();
                    setState(() => _method = m);
                  },
                  child: AnimatedContainer(
                    duration: ShopMotion.d(context, ShopMotion.micro),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _method == m ? p.trustSoft : p.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _method == m ? p.trust : p.outline,
                        width: _method == m ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          m.contains('CCP')
                              ? Icons.mark_email_read_rounded
                              : Icons.credit_card_rounded,
                          size: 20,
                          color: _method == m
                              ? p.trust
                              : p.inkSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(m,
                              style: text.bodyMedium!.copyWith(
                                  fontWeight: FontWeight.w600)),
                        ),
                        Icon(
                          _method == m
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 20,
                          color: _method == m
                              ? p.trust
                              : p.inkTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.infoSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.science_outlined, size: 16, color: p.info),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'شحن تجريبي محلي 100% — لن يُخصم أي مبلغ حقيقي، '
                      'ويُقيّد فورًا في كشف المحفظة.',
                      style:
                          text.labelSmall!.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ShopBusyButton(
              label: _parsed == null || _parsed! <= 0
                  ? 'شحن الرصيد'
                  : 'شحن ${ShopFormat.price(_parsed!)}',
              icon: Icons.add_card_rounded,
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
