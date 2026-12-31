import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';
import 'live_widgets.dart';

class LiveGiftSheet extends ConsumerStatefulWidget {
  const LiveGiftSheet({super.key});
  @override
  ConsumerState<LiveGiftSheet> createState() => _LiveGiftSheetState();
}

class _LiveGiftSheetState extends ConsumerState<LiveGiftSheet> {
  Future<void> _send(Gift g) async {
    final ok = await ref.read(liveControllerProvider.notifier).sendGift(g);
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('الرصيد غير كافٍ')));
  }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final gifts = ref.watch(liveRepoProvider).gifts();
    final retry = ref.read(liveControllerProvider.notifier).retryGift;
    return LiveSheet(
      title: 'الهدايا — الرصيد ${s.wallet}',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final g in gifts)
              _GiftTile(gift: g, state: s, onSend: _send, onRetry: retry),
          ],
        ),
      ),
    );
  }
}

class _GiftTile extends StatelessWidget {
  final Gift gift;
  final LiveState state;
  final Future<void> Function(Gift) onSend;
  final Future<void> Function(int) onRetry;
  const _GiftTile(
      {required this.gift, required this.state, required this.onSend, required this.onRetry});

  @override
  Widget build(BuildContext c) {
    // لا كائن Gift وهمي: نقرأ آخر إرسال حقيقي لهذه الهدية فقط.
    final history = state.giftSends.where((e) => e.gift.id == gift.id).toList();
    final last = history.isEmpty ? null : history.last;
    final pending = last != null && last.status == GiftSendStatus.pending;
    final failed = last != null && last.status == GiftSendStatus.failed;
    final afford = state.wallet >= gift.cost;

    return Semantics(
      button: true,
      label: '${gift.name}، ${gift.cost}${afford ? '' : '، الرصيد غير كافٍ'}',
      child: InkWell(
        onTap: pending ? null : () => onSend(gift),
        borderRadius: BorderRadius.circular(12),
        child: Opacity(
          opacity: afford ? 1 : 0.5,
          child: Container(
            width: 84,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: LiveTheme.chip, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              SizedBox(
                width: 32,
                height: 32,
                child: Stack(alignment: Alignment.center, children: [
                  Opacity(
                    opacity: pending ? 0.3 : 1,
                    child: Icon(gift.icon, size: 30, color: LiveTheme.gold),
                  ),
                  if (pending)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: LiveTheme.sheetInk),
                    ),
                ]),
              ),
              const SizedBox(height: 6),
              Text(gift.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.sheetInk)),
              Text('${gift.cost}',
                  style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.sheetSub)),
              if (failed)
                TextButton(
                  onPressed: () => onRetry(last.id),
                  child: const Text('إعادة', style: TextStyle(fontSize: 10)),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

class LiveGiftQueueOverlay extends ConsumerWidget {
  const LiveGiftQueueOverlay({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final queue = ref.watch(liveControllerProvider.select((s) => s.giftQueue));
    if (queue.isEmpty) return const SizedBox.shrink();
    return Positioned(
      top: 90,
      left: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final g in queue) _GiftBanner(key: ValueKey(g.id), send: g)],
      ),
    );
  }
}

class _GiftBanner extends ConsumerStatefulWidget {
  final GiftSend send;
  const _GiftBanner({super.key, required this.send});
  @override
  ConsumerState<_GiftBanner> createState() => _GiftBannerState();
}

class _GiftBannerState extends ConsumerState<_GiftBanner> {
  Timer? _t;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;
    // MediaQuery لا يُقرأ في initState؛ هنا المكان الآمن.
    final reduce = MediaQuery.of(context).disableAnimations;
    _t = Timer(Duration(milliseconds: reduce ? 1200 : 2500), () {
      if (!mounted) return;
      ref.read(liveControllerProvider.notifier).dismissGiftAnimation(widget.send.id);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final reduce = MediaQuery.of(c).disableAnimations;
    final child = Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration:
          BoxDecoration(color: LiveTheme.scrim, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(widget.send.gift.icon, size: 20, color: LiveTheme.gold),
        const SizedBox(width: 8),
        Text('أرسل ${widget.send.gift.name}',
            style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
    if (reduce) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: LiveTheme.sheetDur,
      curve: LiveTheme.curve,
      builder: (_, v, ch) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 12), child: ch),
      ),
      child: child,
    );
  }
}
