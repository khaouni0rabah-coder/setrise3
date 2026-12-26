import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/live_comment_model.dart';
import '../../user/screens/user_preview_sheet.dart';
import 'vip_chat_badge.dart';

class LiveChatBar extends StatefulWidget {
  final List<LiveCommentModel> comments;
  final bool isHost;
  const LiveChatBar({super.key, required this.comments, this.isHost = false});
  @override
  State<LiveChatBar> createState() => _LiveChatBarState();
}

class _LiveChatBarState extends State<LiveChatBar> {
  final Set<String> _deleted = {}, _muted = {};
  LiveCommentModel? _pinned;

  static const _vip = {'v1': 'Diamond VIP', 'v2': 'VIP', 'h1': 'Legend'};

  void _moderate(LiveCommentModel c) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) {
        Widget item(IconData icon, String text, VoidCallback run) => ListTile(
              leading: Icon(icon),
              title: Text(text),
              onTap: () {
                Navigator.pop(sheet);
                setState(run);
              },
            );
        return SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            item(Icons.push_pin_outlined, 'تثبيت', () => _pinned = c),
            item(Icons.delete_outline, 'حذف التعليق', () {
              _deleted.add(c.id);
              if (_pinned?.id == c.id) _pinned = null;
            }),
            if (c.userId != 'me')
              item(Icons.volume_off_outlined, 'كتم ${c.userName}', () {
                _muted.add(c.userId);
                if (_pinned?.userId == c.userId) _pinned = null;
              }),
          ]),
        );
      },
    );
  }

  Widget _bubble(LiveCommentModel c, {bool pinned = false}) {
    final vip = _vip[c.userId];
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GestureDetector(
        onTap: () => showUserPreviewSheet(context,
            userId: c.userId, userName: c.userName, username: '@${c.userName}'),
        onLongPress: widget.isHost ? () => _moderate(c) : null,
        child: Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: pinned ? Colors.white24 : Colors.black54,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (pinned) const Icon(Icons.push_pin, size: 12, color: Colors.white),
            if (vip != null) VipChatBadge(vipLevel: vip),
            const SizedBox(width: 4),
            Flexible(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: '${c.userName}: ',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  TextSpan(text: c.text),
                ]),
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.comments
        .where((c) => !_deleted.contains(c.id) && !_muted.contains(c.userId))
        .toList();
    return Column(children: [
      if (_pinned != null) _bubble(_pinned!, pinned: true),
      Expanded(
        child: ListView.builder(
          reverse: true,
          itemCount: visible.length,
          itemBuilder: (_, i) => TweenAnimationBuilder<double>(
            key: ValueKey(visible[i].id),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 250),
            builder: (_, t, child) => Opacity(
              opacity: t,
              child: Transform.translate(
                  offset: Offset(0, 12 * (1 - t)), child: child),
            ),
            child: _bubble(visible[i]),
          ),
        ),
      ),
    ]);
  }
}
