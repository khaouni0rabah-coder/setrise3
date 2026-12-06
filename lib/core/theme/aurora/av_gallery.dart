// Aurora v4 §10 — one Gallery for feed / shop / chat.
import 'package:flutter/material.dart';

import 'av_colors.dart';
import 'av_motion.dart';
import 'av_type_metrics.dart';
import 'av_ui.dart';

class AvGalleryItem {
  final String seed, glyph;
  const AvGalleryItem(this.seed, this.glyph);
}

class AvGallery extends StatefulWidget {
  final List<AvGalleryItem> items;
  final double aspectRatio;
  final bool chatMode, showThumbs;
  final double radius;
  const AvGallery({super.key, required this.items, this.aspectRatio = 3 / 4,
      this.chatMode = false, this.showThumbs = false, this.radius = AvRadius.cardLarge});
  @override
  State<AvGallery> createState() => _AvGalleryState();
}

class _AvGalleryState extends State<AvGallery> {
  final _pc = PageController();
  int _i = 0;
  double _zoom = 1;

  @override
  void dispose() { _pc.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final items = widget.items;
    if (items.isEmpty) {
      return SizedBox(
        height: widget.chatMode ? AvSize.chatMediaCap : 240,
        child: ColoredBox(
          color: c.surfaceVariant,
          child: Center(child: Icon(Icons.broken_image_outlined, size: 32, color: c.textSecondary)),
        ),
      );
    }
    final counter = widget.chatMode || items.length > 6;

    Widget frame = ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: Stack(fit: StackFit.expand, children: [
        LayoutBuilder(builder: (_, box) => PageView.builder(
              controller: _pc,
              physics: AvSnapPhysics(pageSize: box.maxWidth),
              itemCount: items.length,
              onPageChanged: (i) => setState(() { _i = i; _zoom = 1; }),
              itemBuilder: (_, i) => GestureDetector(
                onDoubleTap: () => setState(() => _zoom = _zoom == 1 ? 2.2 : 1),
                child: AnimatedScale(
                  scale: _zoom,
                  duration: AvMotion.standard,
                  curve: AvMotion.standardCurve,
                  child: AvMedia(seed: items[i].seed, glyph: items[i].glyph,
                      glyphSize: widget.chatMode ? 54 : 104),
                ),
              ),
            )),
        if (counter)
          Positioned(right: AvSpace.s8, top: AvSpace.s8,
              child: AvPill(text: '${_i + 1}/${items.length}'))
        else
          Positioned(
            left: 0, right: 0, bottom: AvSpace.s12,
            child: Row(mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(items.length, (d) => AnimatedContainer(
                    duration: AvMotion.micro,
                    width: 6, height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(shape: BoxShape.circle,
                        color: Colors.white.withOpacity(d == _i ? 1 : 0.4)),
                  )),
            ),
          ),
      ]),
    );

    frame = widget.chatMode
        ? SizedBox(height: AvSize.chatMediaCap, child: frame)
        : AspectRatio(aspectRatio: widget.aspectRatio, child: frame);

    if (!widget.showThumbs) return frame;

    return Column(children: [
      frame,
      const SizedBox(height: AvSpace.s8),
      SizedBox(
        height: AvSize.touch,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: AvScroll.bouncing,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: AvSpace.s8),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => _pc.animateToPage(i,
                duration: AvMotion.standard, curve: AvMotion.standardCurve),
            child: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: i == _i ? c.primary : Colors.transparent, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AvMedia(seed: items[i].seed, glyph: items[i].glyph, glyphSize: 20),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}
