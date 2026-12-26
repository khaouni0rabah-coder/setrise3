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
  String _category = 'الكل';
  int _qty = 1;

  List<GiftModel> get _gifts => mockGifts.where((g) => switch (_category) {
        'الشائع' => g.category == 'free' || g.category == 'paid',
        'VIP' => g.category == 'premium',
        'حقيبة الظهر' => g.category == 'free',
        _ => true,
      }).toList();

  int get _total => (_selected?.coinValue ?? 0) * _qty;
  bool get _affordable => _selected != null && _total <= widget.balance;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.5,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(children: [
                Text('رصيد تجريبي: ${widget.balance} 🪙',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800)),
                const Spacer(),
                if (_selected != null)
                  Text('المجموع: $_total 🪙',
                      style: TextStyle(
                          color: _affordable ? Colors.white : Colors.white54,
                          fontWeight: FontWeight.w800)),
              ]),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final cat in const ['الكل', 'الشائع', 'VIP', 'حقيبة الظهر'])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: _category == cat,
                        selectedColor: Colors.white,
                        backgroundColor: Colors.white10,
                        labelStyle: TextStyle(
                            color: _category == cat
                                ? Colors.black
                                : Colors.white70,
                            fontWeight: FontWeight.w800),
                        side: const BorderSide(color: Colors.white14),
                        onSelected: (_) => setState(() {
                          _category = cat;
                          _selected = null;
                        }),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.75),
                itemCount: _gifts.length,
                itemBuilder: (_, i) {
                  final g = _gifts[i];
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
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                const Text('العدد:',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(width: 8),
                for (final q in const [1, 10, 20, 50])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text('×$q'),
                      selected: _qty == q,
                      selectedColor: Colors.white,
                      backgroundColor: Colors.white10,
                      labelStyle: TextStyle(
                          color: _qty == q ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.w800),
                      side: const BorderSide(color: Colors.white14),
                      onSelected: (_) => setState(() => _qty = q),
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor: Colors.white24,
                    minimumSize: const Size.fromHeight(48)),
                onPressed: _affordable
                    ? () => Navigator.pop(context, _selected)
                    : null,
                child: Text(_selected == null
                    ? 'اختر هدية'
                    : _affordable
                        ? 'معاينة ×$_qty • $_total 🪙'
                        : 'الرصيد لا يكفي'),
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
