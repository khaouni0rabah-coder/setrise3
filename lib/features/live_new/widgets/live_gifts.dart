import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import 'live_widgets.dart';

class LiveGiftSheet extends ConsumerWidget {
  const LiveGiftSheet({super.key});
  @override Widget build(BuildContext c, WidgetRef ref) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    final repo = ref.read(liveRepoProvider);
    return LiveSheet(title: 'الهدايا — الرصيد ${s.wallet}', child: Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(spacing: 12, runSpacing: 12, children: repo.gifts().map((g) {
        final pending = s.giftSends.any((e) => e.gift.id == g.id && e.status == GiftSendStatus.pending);
        final failed = s.giftSends.lastWhere((e) => e.gift.id == g.id, orElse: () => const GiftSend(-1, Gift('', '', Icons.card_giftcard, 0, 0), GiftSendStatus.acknowledged));
        return InkWell(
          onTap: pending ? null : () async {
            final ok = await ctl.sendGift(g);
            if (!ok && c.mounted) ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('الرصيد غير كافٍ')));
          },
          child: Container(width: 84, padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: LiveTheme.chip, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              Stack(alignment: Alignment.center, children: [
                Icon(g.icon, size: 30, color: LiveTheme.gold),
                if (pending) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ]),
              const SizedBox(height: 6),
              Text(g.name, style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.sheetInk)),
              Text('${g.cost}', style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.sheetSub)),
              if (failed.status == GiftSendStatus.failed)
                TextButton(onPressed: () => ctl.retryGift(failed.id), child: const Text('إعادة', style: TextStyle(fontSize: 10))),
            ])),
        );
      }).toList()),
    ));
  }
}

class LiveGiftQueueOverlay extends ConsumerWidget {
  const LiveGiftQueueOverlay({super.key});
  @override Widget build(BuildContext c, WidgetRef ref) {
    final queue = ref.watch(liveControllerProvider.select((s) => s.giftQueue));
    if (queue.isEmpty) return const SizedBox.shrink();
    return Positioned(top: 90, left: 12, child: Column(children: [
      for (final g in queue) _GiftBanner(send: g),
    ]));
  }
}
class _GiftBanner extends ConsumerStatefulWidget {
  final GiftSend send; const _GiftBanner({required this.send});
  @override ConsumerState<_GiftBanner> createState() => _GiftBannerState();
}
class _GiftBannerState extends ConsumerState<_GiftBanner> {
  Timer? _t; bool _started = false;
  @override void didChangeDependencies() { super.didChangeDependencies();
    if (_started) return; _started = true;
    final reduce = MediaQuery.disableAnimationsOf(context);
    _t = Timer(Duration(milliseconds: reduce ? 1200 : 2500),
      () { if (mounted) ref.read(liveControllerProvider.notifier).dismissGiftAnimation(widget.send.id); }); }
  @override void dispose() { _t?.cancel(); super.dispose(); }
  @override Widget build(BuildContext c) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final child = Container(margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: LiveTheme.scrim, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.send.gift.icon, size: 20, color: LiveTheme.gold), const SizedBox(width: 8),
        Text('أرسل ${widget.send.gift.name}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      ]));
    return reduce ? child : TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1), duration: LiveTheme.sheetDur, curve: LiveTheme.curve,
      builder: (_, v, ch) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 12), child: ch)),
      child: child);
  }
}
