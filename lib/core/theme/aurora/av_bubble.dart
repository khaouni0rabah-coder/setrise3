// Aurora v4 §12 — asymmetric bubbles, grouping, input bar.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'av_colors.dart';
import 'av_type_metrics.dart';

class AvBubble extends StatelessWidget {
  final String text;
  final bool mine, lastOfGroup;
  const AvBubble({super.key, required this.text, required this.mine, this.lastOfGroup = true});

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final maxW = MediaQuery.of(context).size.width * 0.78;
    final txt = Text(text, style: AvText.bodyMedium.copyWith(color: c.textPrimary));
    if (!mine) {
      return Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2), child: txt),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Color.alphaBlend(c.primary.withOpacity(0.10), c.surfaceVariant),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AvRadius.bubble),
              topRight: const Radius.circular(AvRadius.bubble),
              bottomLeft: const Radius.circular(AvRadius.bubble),
              bottomRight: Radius.circular(lastOfGroup ? AvRadius.bubbleTail : AvRadius.bubble),
            ),
          ),
          child: txt,
        ),
      ),
    );
  }
}

class AvInputBar extends StatefulWidget {
  final ValueChanged<String> onSend;
  final List<String> quick;
  final String hint;
  const AvInputBar({super.key, required this.onSend, this.quick = const [], this.hint = 'اكتب رسالة…'});
  @override
  State<AvInputBar> createState() => _AvInputBarState();
}

class _AvInputBarState extends State<AvInputBar> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() { _ctrl.dispose(); _focus.dispose(); super.dispose(); }

  void _send([String? preset]) {
    final t = (preset ?? _ctrl.text).trim();
    if (t.isEmpty) return;
    HapticFeedback.mediumImpact();
    widget.onSend(t);
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    return Column(children: [
      if (widget.quick.isNotEmpty)
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: widget.quick.map((q) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => _send(q),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AvColors.hairline(c)),
                      ),
                      child: Text(q, style: AvText.caption.copyWith(color: c.textSecondary)),
                    ),
                  ),
                )).toList(),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AvRadius.input),
                border: Border.all(color: _focused ? c.primary : c.divider, width: 1.5),
                boxShadow: _focused
                    ? [BoxShadow(color: AvColors.focusRing(c.primary), spreadRadius: 3)]
                    : null,
              ),
              child: TextField(
                controller: _ctrl, focusNode: _focus,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                style: AvText.bodyMedium.copyWith(color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: AvText.bodyMedium.copyWith(color: c.textSecondary),
                  filled: true, fillColor: c.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AvRadius.input),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
          ),
          const SizedBox(width: AvSpace.s8),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: AvSize.send, height: AvSize.send,
              decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
              child: Icon(Icons.arrow_upward, size: AvSize.iconSmall, color: c.onPrimary),
            ),
          ),
        ]),
      ),
    ]);
  }
}
