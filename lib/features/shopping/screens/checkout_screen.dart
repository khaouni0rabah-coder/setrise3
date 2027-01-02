import 'package:flutter/material.dart';

import '../models/commerce_models.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/product_art.dart';
import '../widgets/shop_feedback.dart';
import '../widgets/topup_sheet.dart';
import 'cart_screen.dart' show CouponSheet;
import 'orders_screen.dart';

/// إتمام الشراء: عنوان، دفع (COD افتراضي، محفظة برصيد حي)، ملخص
/// وإجماليات شفافة، وتأكيد محروس. رصيد المحفظة يُعرض حيًا مع تحذير
/// عدم الكفاية وزر شحن مباشر — لا زر ميت بلا تفسير.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = ShopScope.of(context);
    final p = context.shop;

    return ListenableBuilder(
      listenable: Listenable.merge([s.checkout, s.cart, s.wallet]),
      builder: (context, _) {
        final checkout = s.checkout;
        final cart = s.cart;
        final totals = cart.totals;
        final blocked = checkout.placementError;

        return Scaffold(
          appBar: AppBar(title: const Text('إتمام الشراء')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _AddressSection(checkout: checkout),
              const SizedBox(height: 14),
              _PaymentSection(services: s),
              const SizedBox(height: 14),
              _ItemsCard(lines: cart.selectedLines),
              const SizedBox(height: 14),
              _TotalsCard(services: s),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.infoSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 18, color: p.info),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'متجر تجريبي ببيانات محلية — البطاقة والمحفظة '
                        'محاكاة كاملة داخل الجهاز، ولا خصم حقيقي لأي مبلغ.',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall!
                            .copyWith(color: p.ink, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ),
              if (checkout.error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: p.dangerSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline_rounded,
                          size: 18, color: p.danger),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(checkout.error!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall!
                                .copyWith(color: p.danger)),
                      ),
                      IconButton(
                        tooltip: 'إخفاء',
                        onPressed: checkout.clearError,
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          bottomNavigationBar: Container(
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
                    AnimatedSize(
                      duration:
                          ShopMotion.d(context, ShopMotion.fast),
                      child: blocked != null
                          ? Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline_rounded,
                                      size: 14, color: p.warning),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(blocked,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall!
                                            .copyWith(
                                                color: p.warning,
                                                height: 1.4)),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                    Row(
                      children: [
                        Text('الإجمالي',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall),
                        const Spacer(),
                        Text(ShopFormat.price(totals.total),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(
                                    color: p.priceColor,
                                    fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ShopBusyButton(
                      label: cart.paymentMethod == PaymentMethod.cod
                          ? 'تأكيد الطلب — ادفع عند الاستلام'
                          : cart.paymentMethod == PaymentMethod.wallet
                              ? 'ادفع من المحفظة وأكّد الطلب'
                              : 'تأكيد الطلب',
                      icon: Icons.verified_rounded,
                      busy: checkout.placing,
                      onPressed: blocked != null
                          ? null
                          : () async {
                              final order =
                                  await checkout.placeOrder();
                              if (!context.mounted) return;
                              if (order != null) {
                                ShopHaptics.milestone();
                                Navigator.pushReplacement(
                                  context,
                                  ShopMotion.route(
                                      OrderSuccessScreen(order: order)),
                                );
                              }
                            },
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

class _AddressSection extends StatelessWidget {
  const _AddressSection({required this.checkout});

  final dynamic checkout; // CheckoutController

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final addr = checkout.selectedAddress as Address?;

    return Container(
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
              Icon(Icons.location_on_rounded, size: 20, color: p.brand),
              const SizedBox(width: 8),
              Text('عنوان التوصيل',
                  style: text.titleSmall!
                      .copyWith(fontWeight: FontWeight.w800)),
              const Spacer(),
              TextButton(
                onPressed: () =>
                    _AddressPickerSheet.show(context, checkout),
                child: Text(addr == null ? 'إضافة' : 'تغيير'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (addr == null)
            Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    size: 16, color: p.warning),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('أضف عنوانًا لكي نعرف أين نوصل طلبك',
                      style: text.bodySmall!
                          .copyWith(color: p.warning)),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.surfaceAlt,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(addr.label,
                          style: text.labelSmall!
                              .copyWith(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(addr.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(addr.formatted, style: text.bodySmall),
                const SizedBox(height: 2),
                Text(addr.phone, style: text.labelSmall),
              ],
            ),
        ],
      ),
    );
  }
}

abstract final class _AddressPickerSheet {
  static void show(BuildContext context, dynamic checkout) {
    ShopSheet.show(
      context,
      child: ListenableBuilder(
        listenable: checkout as Listenable,
        builder: (context, _) {
          final p = context.shop;
          final text = Theme.of(context).textTheme;
          final addresses = checkout.addresses as List<Address>;
          final selectedId =
              (checkout.selectedAddress as Address?)?.id;

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ShopSheetHandle(),
                const ShopSheetHeader('عناوين التوصيل'),
                FilledButton.tonalIcon(
                  onPressed: () =>
                      AddressFormSheet.show(context, checkout),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('إضافة عنوان جديد'),
                ),
                const SizedBox(height: 10),
                for (final addr in addresses)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        checkout.selectAddress(addr.id);
                        ShopHaptics.select();
                        Navigator.pop(context);
                      },
                      child: AnimatedContainer(
                        duration: ShopMotion.d(
                            context, ShopMotion.micro),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: selectedId == addr.id
                              ? p.brandSoft
                              : p.surfaceAlt,
                          borderRadius:
                              BorderRadius.circular(14),
                          border: Border.all(
                            color: selectedId == addr.id
                                ? p.brand
                                : p.outline,
                            width:
                                selectedId == addr.id ? 1.6 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selectedId == addr.id
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              size: 20,
                              color: selectedId == addr.id
                                  ? p.brand
                                  : p.inkTertiary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(addr.label,
                                          style: text
                                              .titleSmall!
                                              .copyWith(
                                                  fontWeight:
                                                      FontWeight
                                                          .w800)),
                                      if (addr.isDefault) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding:
                                              const EdgeInsets
                                                  .symmetric(
                                                  horizontal: 6,
                                                  vertical: 2),
                                          decoration:
                                              BoxDecoration(
                                            color:
                                                p.successSoft,
                                            borderRadius:
                                                BorderRadius
                                                    .circular(
                                                        6),
                                          ),
                                          child: Text(
                                              'افتراضي',
                                              style: text
                                                  .labelSmall!
                                                  .copyWith(
                                                      color: p
                                                          .successDeep,
                                                      fontSize:
                                                          10)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(addr.formatted,
                                      style: text.bodySmall),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'تعديل العنوان',
                              onPressed: () =>
                                  AddressFormSheet.show(context,
                                      checkout,
                                      address: addr),
                              icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

abstract final class AddressFormSheet {
  static void show(BuildContext context, dynamic checkout,
      {Address? address}) {
    ShopSheet.show(
      context,
      child: _AddressForm(checkout: checkout, address: address),
    );
  }
}

class _AddressForm extends StatefulWidget {
  const _AddressForm({required this.checkout, this.address});

  final dynamic checkout;
  final Address? address;

  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm> {
  late final _label =
      TextEditingController(text: widget.address?.label ?? 'المنزل');
  late final _name =
      TextEditingController(text: widget.address?.fullName ?? '');
  late final _phone =
      TextEditingController(text: widget.address?.phone ?? '');
  late final _city =
      TextEditingController(text: widget.address?.city ?? '');
  late final _district =
      TextEditingController(text: widget.address?.district ?? '');
  late final _street =
      TextEditingController(text: widget.address?.street ?? '');
  late final _details =
      TextEditingController(text: widget.address?.details ?? '');
  late bool _isDefault = widget.address?.isDefault ?? false;
  Map<String, String> _errors = {};

  @override
  void dispose() {
    for (final c in [
      _label, _name, _phone, _city, _district, _street, _details
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final address = Address(
      id: widget.address?.id ??
          'a${DateTime.now().millisecondsSinceEpoch}',
      label: _label.text.trim().isEmpty ? 'عنوان' : _label.text.trim(),
      fullName: _name.text,
      phone: _phone.text,
      city: _city.text,
      district: _district.text,
      street: _street.text,
      details: _details.text,
      isDefault: _isDefault,
    );
    final errors = widget.checkout.upsertAddress(address)
        as Map<String, String>?;
    if (errors != null) {
      setState(() => _errors = errors);
      return;
    }
    ShopHaptics.confirm();
    Navigator.pop(context);
    ShopToast.show(context, 'تم حفظ العنوان',
        tone: ShopToastTone.success);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف العنوان؟'),
        content: const Text('سيُحذف هذا العنوان من قائمتك.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('تراجع'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: context.shop.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.checkout.deleteAddress(widget.address!.id);
      Navigator.pop(context);
      ShopToast.show(context, 'حُذف العنوان');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final maxH = MediaQuery.sizeOf(context).height * 0.9;
    final editing = widget.address != null;

    InputDecoration field(String label, String key,
            {TextInputType? keyboard, IconData? icon}) =>
        InputDecoration(
          labelText: label,
          errorText: _errors[key],
          prefixIcon: icon == null ? null : Icon(icon, size: 20),
        );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShopSheetHandle(),
            ShopSheetHeader(editing ? 'تعديل العنوان' : 'عنوان جديد'),
            Wrap(
              spacing: 8,
              children: [
                for (final l in ['المنزل', 'العمل', 'أخرى'])
                  ChoiceChip(
                    label: Text(l),
                    selected: _label.text == l,
                    onSelected: (_) =>
                        setState(() => _label.text = l),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: field('الاسم الكامل', 'fullName',
                  icon: Icons.person_outline_rounded),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: field('رقم الجوال (05xxxxxxxx)', 'phone',
                  icon: Icons.phone_outlined),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _city,
                    textInputAction: TextInputAction.next,
                    decoration: field('المدينة', 'city'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _district,
                    textInputAction: TextInputAction.next,
                    decoration: field('الحي', 'district'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _street,
              textInputAction: TextInputAction.next,
              decoration: field('الشارع', 'street'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _details,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'تفاصيل إضافية (اختياري)',
                hintText: 'رقم المبنى، الشقة، علامة مميزة…',
                alignLabelWithHint: true,
              ),
            ),
            SwitchListTile(
              value: _isDefault,
              onChanged: (v) => setState(() => _isDefault = v),
              title: Text('اجعله العنوان الافتراضي',
                  style: text.bodyMedium),
              contentPadding: EdgeInsets.zero,
            ),
            if (editing)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _delete,
                  style: TextButton.styleFrom(
                      foregroundColor: p.danger),
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 18),
                  label: const Text('حذف هذا العنوان'),
                ),
              ),
            const SizedBox(height: 8),
            ShopBusyButton(
              label: 'حفظ العنوان',
              icon: Icons.check_rounded,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentSection extends StatelessWidget {
  const _PaymentSection({required this.services});

  final ShopServices services;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final cart = services.cart;
    final wallet = services.wallet;
    final walletShort =
        cart.totals.total > wallet.balance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.payments_rounded, size: 20, color: p.brand),
            const SizedBox(width: 8),
            Text('طريقة الدفع',
                style: text.titleSmall!
                    .copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 10),
        for (final method in PaymentMethod.values) ...[
          _PaymentCard(
            method: method,
            selected: cart.paymentMethod == method,
            enabled: method != PaymentMethod.cod ||
                cart.codAvailableForSelection,
            reason: method == PaymentMethod.cod &&
                    !cart.codAvailableForSelection
                ? 'بعض المنتجات المحددة لا تدعم هذا الخيار — أزلها أو اختر طريقة أخرى'
                : null,
            subtitleOverride: method == PaymentMethod.wallet
                ? 'الرصيد المتاح: ${ShopFormat.price(wallet.balance)}'
                : null,
            extraNote: method == PaymentMethod.wallet && walletShort
                ? 'الرصيد لا يغطي الإجمالي (${ShopFormat.price(cart.totals.total)}) — اشحن ثم أكمل.'
                : null,
            extraAction: method == PaymentMethod.wallet && walletShort
                ? () => TopupSheet.show(context, wallet: wallet)
                : null,
            extraActionLabel: 'شحن المحفظة',
            onTap: () {
              ShopHaptics.select();
              services.checkout.setPaymentMethod(method);
            },
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.method,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.reason,
    this.subtitleOverride,
    this.extraNote,
    this.extraAction,
    this.extraActionLabel,
  });

  final PaymentMethod method;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  final String? reason;
  final String? subtitleOverride;
  final String? extraNote;
  final VoidCallback? extraAction;
  final String? extraActionLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: method.label,
      child: ExcludeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: AnimatedContainer(
            duration: ShopMotion.d(context, ShopMotion.micro),
            curve: ShopMotion.standardCurve,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? p.brandSoft : p.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? p.brand : p.outline,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected ? p.brand : p.surfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(method.icon,
                      size: 20,
                      color:
                          selected ? p.onBrand : p.inkSecondary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(method.label,
                                style: text.titleSmall!.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: enabled
                                      ? p.ink
                                      : p.inkDisabled,
                                )),
                          ),
                          if (method == PaymentMethod.cod) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2),
                              decoration: BoxDecoration(
                                color: p.successSoft,
                                borderRadius:
                                    BorderRadius.circular(6),
                              ),
                              child: Text('موصى به',
                                  style: text.labelSmall!
                                      .copyWith(
                                          color: p.successDeep,
                                          fontSize: 10,
                                          fontWeight:
                                              FontWeight.w800)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(subtitleOverride ?? method.tagline,
                          style: text.labelSmall!.copyWith(
                            color: enabled
                                ? p.inkSecondary
                                : p.inkDisabled,
                          )),
                      if (method == PaymentMethod.cod &&
                          selected) ...[
                        const SizedBox(height: 4),
                        Text(
                          'تُضاف رسوم ${ShopFormat.price(ShopConstants.codFee)} — تعاين وتَدفع عند وصول طلبك.',
                          style: text.labelSmall!
                              .copyWith(color: p.trust),
                        ),
                      ],
                      if (extraNote != null) ...[
                        const SizedBox(height: 4),
                        Text(extraNote!,
                            style: text.labelSmall!.copyWith(
                                color: p.warning, height: 1.4)),
                        if (extraAction != null)
                          Align(
                            alignment:
                                AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: extraAction,
                              icon: const Icon(Icons.add_card_rounded,
                                  size: 16),
                              label: Text(extraActionLabel ?? ''),
                            ),
                          ),
                      ],
                      if (reason != null) ...[
                        const SizedBox(height: 4),
                        Text(reason!,
                            style: text.labelSmall!.copyWith(
                                color: p.warning, height: 1.4)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration:
                      ShopMotion.d(context, ShopMotion.micro),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color:
                        selected ? p.brand : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          selected ? p.brand : p.outlineStrong,
                      width: 1.6,
                    ),
                  ),
                  child: selected
                      ? Icon(Icons.check_rounded,
                          size: 14, color: p.onBrand)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.lines});

  final List<dynamic> lines; // List<CartLine>

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    return Container(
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
              Icon(Icons.inventory_2_rounded,
                  size: 18, color: p.brand),
              const SizedBox(width: 8),
              Text('المنتجات (${lines.length})',
                  style: text.titleSmall!
                      .copyWith(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 10),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  ProductArtThumb(
                    icon: line.product.artIcon as IconData,
                    seed: line.product.artSeed as int,
                    size: 44,
                    radius: 10,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(line.product.title as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall),
                        if ((line.variantLabel as String)
                            .isNotEmpty)
                          Text(line.variantLabel as String,
                              style: text.labelSmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('×${line.quantity}',
                      style: text.labelMedium!
                          .copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(width: 10),
                  Text(ShopFormat.price(line.lineTotal as double),
                      style: text.labelMedium!
                          .copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.services});

  final ShopServices services;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final cart = services.cart;
    final totals = cart.totals;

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
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: cart.coupon != null && cart.couponIsActive
                ? Row(
                    children: [
                      Icon(Icons.confirmation_number_rounded,
                          size: 16, color: p.coupon),
                      const SizedBox(width: 6),
                      Text(cart.coupon!.code,
                          style: text.labelMedium!.copyWith(
                              color: p.coupon,
                              fontWeight: FontWeight.w800)),
                      const Spacer(),
                      TextButton(
                        onPressed: cart.removeCoupon,
                        child: const Text('إزالة'),
                      ),
                    ],
                  )
                : TextButton.icon(
                    onPressed: () => CouponSheet.show(context,
                        cart: cart, shop: services.shop),
                    icon: Icon(Icons.confirmation_number_outlined,
                        size: 16, color: p.coupon),
                    label: const Text('أضف كوبون خصم'),
                  ),
          ),
        ],
      ),
    );
  }
}
