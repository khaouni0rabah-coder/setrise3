import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/mock_gifts.dart';
import '../models/gift_model.dart';

Future<void> showProGiftSheet(BuildContext context, int balance) async {
  final gift = await showModalBottomSheet<GiftModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.black,
    builder: (_) => _GiftSheet(balance: balance),
  );
  if (gift != null && context.mounted) _playPreview(context, gift);
}

class _GiftSheet extends StatefulWidget {
  final int balance;
  const _GiftSheet({required this.balance});
  @override
  State<_GiftSheet> createState() => _GiftSheetState();
}

class _GiftSheetState extends State<_GiftSheet> {
  GiftModel? _selected;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.5,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('رصيد تجريبي: ${widget.balance} 🪙',
                  style: const TextStyle(color: Colors.white)),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.75),
                itemCount: mockGifts.length,
                itemBuilder: (_, i) {
                  final g = mockGifts[i];
                  final on = _selected?.id == g.id;
                  return Semantics(
                    button: true,
                    selected: on,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selected = g);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: on ? Colors.white12 : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: on ? Colors.white : Colors.white12),
                        ),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: on ? 1.25 : 1,
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOutBack,
                                child: Text(g.animationEmoji,
                                    style: const TextStyle(fontSize: 32)),
                              ),
                              const SizedBox(height: 6),
                              Text(g.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 11)),
                              Text('${g.coinValue} 🪙',
                                  style: const TextStyle(
                                      color: Colors.white60, fontSize: 10)),
                            ]),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.white24,
                    minimumSize: const Size.fromHeight(48)),
                onPressed: _selected == null
                    ? null
                    : () => Navigator.pop(context, _selected),
                child: const Text('معاينة الهدية'),
              ),
            ),
          ]),
        ),
      );
}

void _playPreview(BuildContext context, GiftModel gift) {
  final still = MediaQuery.of(context).disableAnimations;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1600),
          onEnd: () => entry.remove(),
          builder: (_, t, __) => Opacity(
            opacity: t > 0.75 ? (1 - t) * 4 : 1,
            child: Transform.scale(
              scale:
                  still ? 1 : Curves.elasticOut.transform((t * 2).clamp(0, 1)),
              child: Material(
                color: Colors.transparent,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(gift.animationEmoji,
                      style: const TextStyle(fontSize: 120)),
                  const Text('معاينة، لم تُرسل',
                      style: TextStyle(color: Colors.white, fontSize: 14)),
                ]),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  Overlay.of(context).insert(entry);
}
