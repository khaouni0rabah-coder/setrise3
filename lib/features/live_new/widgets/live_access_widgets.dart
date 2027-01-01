import 'package:flutter/material.dart';
import '../models/live_access_models.dart';
import '../theme/live_theme.dart';
import 'live_widgets.dart';

class AccessBadge extends StatelessWidget {
  final LiveAccessMode mode;
  final int price;
  const AccessBadge(this.mode, {super.key, this.price = 0});
  @override
  Widget build(BuildContext c) {
    final icon = mode == LiveAccessMode.ticket
        ? Icons.confirmation_number_outlined
        : mode == LiveAccessMode.invite ? Icons.lock_outline : Icons.public;
    final label = mode == LiveAccessMode.ticket ? '$price' : accessModeLabel(mode);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: LiveTheme.scrim,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LiveTheme.outline),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: LiveTheme.onMedia),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(
            color: LiveTheme.onMedia, fontSize: 11, fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()])),
      ]),
    );
  }
}

/// مسرح مقفل صادق: لا وسائط وهمية ولا معاينة مختلقة.
class LockedStage extends StatelessWidget {
  final String title, hostName;
  final PrivateRoomKind kind;
  const LockedStage({super.key, required this.title, required this.hostName,
      required this.kind});
  @override
  Widget build(BuildContext c) => Container(
    color: LiveTheme.surface,
    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(kind == PrivateRoomKind.audio ? Icons.graphic_eq : Icons.lock_outline,
          size: 56, color: LiveTheme.textDisabled),
      const SizedBox(height: 12),
      Text('المحتوى مقفل', style: LiveTheme.t(c, 16, FontWeight.w800, LiveTheme.onMedia)),
      const SizedBox(height: 6),
      Text('$hostName • $title', textAlign: TextAlign.center,
          style: LiveTheme.t(c, 12, FontWeight.w500, LiveTheme.onMediaSub)),
    ])),
  );
}

class StepperRow extends StatelessWidget {
  final String label;
  final int value, min, max, step;
  final ValueChanged<int> onChanged;
  final String? suffix;
  const StepperRow({super.key, required this.label, required this.value,
      required this.onChanged, this.min = 0, this.max = 999, this.step = 1,
      this.suffix});
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    child: Row(children: [
      Expanded(child: Text(label,
          style: LiveTheme.t(c, 15, FontWeight.w600, LiveTheme.sheetInk))),
      IconButton(tooltip: 'إنقاص',
        onPressed: value - step < min ? null : () => onChanged(value - step),
        icon: const Icon(Icons.remove_circle_outline, color: LiveTheme.sheetInk)),
      SizedBox(width: 64, child: Text(
        suffix == null ? '$value' : '$value $suffix',
        textAlign: TextAlign.center,
        style: LiveTheme.t(c, 15, FontWeight.w800, LiveTheme.sheetInk))),
      IconButton(tooltip: 'زيادة',
        onPressed: value + step > max ? null : () => onChanged(value + step),
        icon: const Icon(Icons.add_circle_outline, color: LiveTheme.sheetInk)),
    ]),
  );
}

/// زر شراء بهندسة ثابتة وحالات صادقة، بما فيها النتيجة غير المعروفة.
/// يُستخدم دائماً داخل لوحة فاتحة → onLight.
class PurchaseButton extends StatelessWidget {
  final TicketPurchase? purchase;
  final int price, wallet;
  final bool isFull;
  final VoidCallback onBuy;
  final ValueChanged<String> onReconcile;
  const PurchaseButton({super.key, required this.purchase, required this.price,
      required this.wallet, required this.isFull, required this.onBuy,
      required this.onReconcile});

  @override
  Widget build(BuildContext c) {
    final st = purchase?.status ?? TicketPurchaseStatus.idle;
    final busy = st == TicketPurchaseStatus.creating ||
        st == TicketPurchaseStatus.awaitingConfirmation ||
        st == TicketPurchaseStatus.confirming;
    if (st == TicketPurchaseStatus.unknown) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: LiveTheme.chip,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LiveTheme.hair)),
          child: Text('النتيجة غير معروفة — لم يُخصم تأكيد نهائي بعد. استعلم قبل إعادة المحاولة.',
              style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.sheetInk)),
        ),
        const SizedBox(height: 8),
        LiveButton(label: 'استعلام عن العملية', onLight: true, onTap: () => onReconcile(purchase!.id)),
      ]);
    }
    if (st == TicketPurchaseStatus.failed) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.error_outline, size: 16, color: LiveTheme.danger),
          const SizedBox(width: 6),
          Expanded(child: Text(purchase?.message ?? 'فشل الشراء',
              style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.sheetInk))),
        ]),
        const SizedBox(height: 8),
        LiveButton(label: 'إعادة المحاولة', onLight: true, onTap: isFull ? null : onBuy),
      ]);
    }
    return LiveButton(
      label: isFull ? 'الغرفة ممتلئة' : 'شراء تذكرة — $price',
      onLight: true,
      loading: busy,
      disabled: isFull || price > wallet,
      onTap: onBuy,
    );
  }
}

class ContactTile extends StatelessWidget {
  final LiveContact contact;
  final bool selected;
  final VoidCallback onTap;
  const ContactTile(this.contact, {super.key, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext c) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(children: [
        CircleAvatar(radius: 18, backgroundColor: LiveTheme.chip,
            child: Text(contact.name[0],
                style: LiveTheme.t(c, 14, FontWeight.w700, LiveTheme.sheetInk))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(contact.name, style: LiveTheme.t(c, 14, FontWeight.w600, LiveTheme.sheetInk)),
          Text(contact.handle, style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.sheetSub)),
        ])),
        Icon(selected ? Icons.check_circle : Icons.circle_outlined,
            color: selected ? LiveTheme.ok : LiveTheme.sheetSub),
      ]),
    ),
  );
}
