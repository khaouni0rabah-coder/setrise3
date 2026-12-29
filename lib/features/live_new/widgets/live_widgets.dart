import 'package:flutter/material.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';

/// زر هندسة ثابتة: لا يقفز أبداً بين الحالات.
class LiveButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading, disabled, primary;
  final IconData? icon;
  const LiveButton({super.key, required this.label, this.onTap, this.loading = false,
      this.disabled = false, this.primary = true, this.icon});
  @override
  Widget build(BuildContext c) {
    final blocked = disabled || loading || onTap == null;
    return SizedBox(
      height: 52,
      child: Opacity(
        opacity: disabled ? .5 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(LiveTheme.rPill),
            onTap: blocked ? null : onTap,
            child: Ink(
              decoration: BoxDecoration(
                gradient: primary ? LiveTheme.cta : null,
                color: primary ? null : LiveTheme.chip,
                borderRadius: BorderRadius.circular(LiveTheme.rPill),
              ),
              child: Stack(alignment: Alignment.center, children: [
                Opacity(
                  opacity: loading ? 0 : 1,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (icon != null) ...[Icon(icon, size: 20,
                        color: primary ? Colors.white : LiveTheme.sheetInk),
                      const SizedBox(width: 8)],
                    Text(label, style: LiveTheme.t(c, 16, FontWeight.w700,
                        primary ? Colors.white : LiveTheme.sheetInk)),
                  ]),
                ),
                if (loading)
                  const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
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
  const ToolItem(this.icon, this.label, this.onTap, {super.key, this.dot = false});
  @override
  Widget build(BuildContext c) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 72, height: 72,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Stack(clipBehavior: Clip.none, children: [
              Icon(icon, size: 26, color: LiveTheme.onMedia),
              if (dot) const Positioned(right: -4, top: -4,
                  child: CircleAvatar(radius: 4, backgroundColor: LiveTheme.danger)),
            ]),
            const SizedBox(height: 6),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: LiveTheme.t(c, 11, FontWeight.w500, LiveTheme.onMedia)),
          ]),
        ),
      );
}

class SeatBubble extends StatelessWidget {
  final LiveSeat seat;
  final bool showEmpty;
  final VoidCallback onTap;
  const SeatBubble(this.seat, {super.key, required this.showEmpty, required this.onTap});
  @override
  Widget build(BuildContext c) {
    final u = seat.user;
    if (u == null && !showEmpty) return const SizedBox(width: 64, height: 64);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        width: 64, height: 64,
        child: u == null
            ? Container(
                decoration: BoxDecoration(shape: BoxShape.circle,
                    color: Colors.white.withOpacity(.14)),
                child: const Icon(Icons.add, color: Colors.white70))
            : Stack(alignment: Alignment.center, children: [
                CircleAvatar(radius: 30,
                    backgroundColor: Color.fromARGB(255, 40, 40, 46),
                    child: Text(u.name[0],
                        style: const TextStyle(color: Colors.white, fontSize: 20))),
                if (seat.status == SeatStatus.muted)
                  const Positioned(bottom: 0, right: 0,
                      child: CircleAvatar(radius: 10, backgroundColor: LiveTheme.danger,
                          child: Icon(Icons.mic_off, size: 12, color: Colors.white))),
              ]),
      ),
    );
  }
}

class LiveSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget> actions;
  const LiveSheet({super.key, required this.title, required this.child, this.actions = const []});
  @override
  Widget build(BuildContext c) => Container(
        decoration: const BoxDecoration(color: LiveTheme.sheet,
            borderRadius: BorderRadius.vertical(top: Radius.circular(LiveTheme.rSheet))),
        padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(children: [
                IconButton(onPressed: () => Navigator.pop(c),
                    icon: const Icon(Icons.close, color: LiveTheme.sheetInk)),
                Expanded(child: Text(title, textAlign: TextAlign.center,
                    style: LiveTheme.t(c, 17, FontWeight.w800, LiveTheme.sheetInk))),
                ...actions,
                if (actions.isEmpty) const SizedBox(width: 48),
              ]),
            ),
            Flexible(child: SingleChildScrollView(child: child)),
          ]),
        ),
      );
}

class SheetRow extends StatelessWidget {
  final String label;
  final String? value;
  final bool? toggle;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  const SheetRow(this.label, {super.key, this.value, this.toggle, this.onToggle, this.onTap});
  @override
  Widget build(BuildContext c) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(children: [
            Expanded(child: Text(label,
                style: LiveTheme.t(c, 15, FontWeight.w600, LiveTheme.sheetInk))),
            if (toggle != null)
              Switch(value: toggle!, onChanged: onToggle, activeColor: LiveTheme.ctaA)
            else ...[
              if (value != null)
                Text(value!, style: LiveTheme.t(c, 14, FontWeight.w500, LiveTheme.sheetSub)),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_left, color: LiveTheme.sheetSub),
            ],
          ]),
        ),
      );
}
