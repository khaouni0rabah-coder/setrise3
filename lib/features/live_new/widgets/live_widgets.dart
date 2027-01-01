import 'package:flutter/material.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';

/// زر بهندسة ثابتة. الأساسي فاتح صلب فوق الداكن، وداكن صلب فوق الفاتح
/// عبر [onLight] — لا أبيض-على-أبيض ولا داكن-على-داكن.
class LiveButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading, disabled, primary, onLight;
  final IconData? icon;
  const LiveButton({
    super.key,
    required this.label,
    this.onTap,
    this.loading = false,
    this.disabled = false,
    this.primary = true,
    this.onLight = false,
    this.icon,
  });

  @override
  Widget build(BuildContext c) {
    final blocked = disabled || loading || onTap == null;
    final Color bg, fg, edge;
    if (primary) {
      if (onLight) {
        bg = LiveTheme.lightText;
        fg = LiveTheme.lightCanvas;
        edge = LiveTheme.lightText;
      } else {
        bg = LiveTheme.actionPrimary;
        fg = LiveTheme.onActionPrimary;
        edge = LiveTheme.outline;
      }
    } else {
      bg = LiveTheme.chip;
      fg = LiveTheme.sheetInk;
      edge = LiveTheme.hair;
    }
    final radius = BorderRadius.circular(LiveTheme.rPill);
    return SizedBox(
      height: 52,
      child: Opacity(
        opacity: disabled ? 0.55 : 1,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: radius,
              border: Border.all(color: edge),
            ),
            child: InkWell(
              borderRadius: radius,
              onTap: blocked ? null : onTap,
              child: Stack(alignment: Alignment.center, children: [
                Opacity(
                  opacity: loading ? 0 : 1,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (icon != null) ...[
                        Icon(icon, size: 20, color: fg),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: LiveTheme.t(c, 16, FontWeight.w700, fg)),
                      ),
                    ]),
                  ),
                ),
                if (loading)
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class ToolItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool dot;
  final Color color;
  const ToolItem(this.icon, this.label, this.onTap,
      {super.key, this.dot = false, this.color = LiveTheme.onMedia});

  @override
  Widget build(BuildContext c) => Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 72,
            height: 72,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Stack(clipBehavior: Clip.none, children: [
                Icon(icon, size: 26, color: color),
                if (dot)
                  const Positioned(
                    right: -4,
                    top: -4,
                    child: CircleAvatar(radius: 4, backgroundColor: LiveTheme.danger),
                  ),
              ]),
              const SizedBox(height: 6),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LiveTheme.t(c, 11, FontWeight.w500, color)),
            ]),
          ),
        ),
      );
}

class SeatBubble extends StatelessWidget {
  final LiveSeat seat;
  final bool showEmpty;
  final VoidCallback onTap;
  const SeatBubble(this.seat,
      {super.key, required this.showEmpty, required this.onTap});

  @override
  Widget build(BuildContext c) {
    final u = seat.user;
    if (u == null && !showEmpty) return const SizedBox(width: 64, height: 64);
    final muted = seat.status == SeatStatus.muted;
    return Semantics(
      button: true,
      label: u == null
          ? 'مقعد ${seat.index} فارغ'
          : '${u.name}، مقعد ${seat.index}${muted ? '، مكتوم' : ''}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 64,
          height: 64,
          child: u == null
              ? Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: LiveTheme.surfaceRaised,
                    border: Border.all(color: LiveTheme.outline),
                  ),
                  child: const Icon(Icons.add, color: LiveTheme.onMediaSub))
              : Stack(alignment: Alignment.center, children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: LiveTheme.surfaceRaised,
                    child: Text(u.name[0],
                        style: LiveTheme.t(c, 20, FontWeight.w700, LiveTheme.onMedia)),
                  ),
                  if (muted)
                    const Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 10,
                        backgroundColor: LiveTheme.danger,
                        child: Icon(Icons.mic_off, size: 12, color: LiveTheme.onMedia),
                      ),
                    ),
                ]),
        ),
      ),
    );
  }
}

/// لوحة سفلية فاتحة تملك ثيمها — لا ترث ثيم التطبيق الداكن فتعمى عناصرها.
class LiveSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget> actions;
  const LiveSheet(
      {super.key, required this.title, required this.child, this.actions = const []});

  static final ThemeData _sheetTheme =
      ThemeData(brightness: Brightness.light, useMaterial3: true);

  @override
  Widget build(BuildContext c) {
    final maxH = MediaQuery.of(c).size.height * 0.85;
    return Theme(
      data: _sheetTheme,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: Container(
          decoration: const BoxDecoration(
            color: LiveTheme.sheet,
            borderRadius: BorderRadius.vertical(top: Radius.circular(LiveTheme.rSheet)),
          ),
          padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
          child: SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(children: [
                  IconButton(
                    tooltip: 'إغلاق',
                    onPressed: () => Navigator.pop(c),
                    icon: const Icon(Icons.close, color: LiveTheme.sheetInk),
                  ),
                  Expanded(
                    child: Text(title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LiveTheme.t(c, 17, FontWeight.w800, LiveTheme.sheetInk)),
                  ),
                  if (actions.isEmpty)
                    const SizedBox(width: 48)
                  else
                    ...actions,
                ]),
              ),
              Flexible(child: SingleChildScrollView(child: child)),
            ]),
          ),
        ),
      ),
    );
  }
}

class SheetRow extends StatelessWidget {
  final String label;
  final String? value;
  final bool? toggle;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  const SheetRow(this.label,
      {super.key, this.value, this.toggle, this.onToggle, this.onTap});

  @override
  Widget build(BuildContext c) {
    final row = InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(children: [
          Expanded(
            child: Text(label, style: LiveTheme.t(c, 15, FontWeight.w600, LiveTheme.sheetInk)),
          ),
          if (toggle != null)
            Switch(value: toggle!, onChanged: onToggle, activeThumbColor: LiveTheme.ctaA)
          else ...[
            if (value != null)
              Text(value!, style: LiveTheme.t(c, 14, FontWeight.w500, LiveTheme.sheetSub)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_left, color: LiveTheme.sheetSub),
          ],
        ]),
      ),
    );
    return toggle == null ? row : MergeSemantics(child: row);
  }
}
