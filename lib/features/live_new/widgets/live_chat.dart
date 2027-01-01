import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/live_controller.dart';
import '../models/live_models.dart';
import '../theme/live_theme.dart';

class LiveConnectionBanner extends ConsumerWidget {
  const LiveConnectionBanner({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final conn = ref.watch(liveControllerProvider.select((s) => s.conn));
    final ctl = ref.read(liveControllerProvider.notifier);
    String? msg;
    IconData? icon;
    switch (conn) {
      case LiveConnection.connecting:
      case LiveConnection.initializing:
        msg = 'جارٍ الاتصال…'; icon = Icons.sync; break;
      case LiveConnection.reconnecting:
        msg = 'إعادة الاتصال…'; icon = Icons.sync_problem; break;
      case LiveConnection.degraded:
        msg = 'اتصال ضعيف'; icon = Icons.signal_cellular_alt; break;
      case LiveConnection.disconnected:
        msg = 'انقطع الاتصال'; icon = Icons.cloud_off; break;
      case LiveConnection.permissionDenied:
        msg = 'الأذونات مرفوضة'; icon = Icons.no_photography; break;
      default:
        return const SizedBox.shrink();
    }
    final recoverable = conn == LiveConnection.disconnected ||
        conn == LiveConnection.permissionDenied;
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: LiveTheme.scrim, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icon, size: 16, color: LiveTheme.onMedia),
        const SizedBox(width: 8),
        Expanded(child: Text(msg!, style: LiveTheme.t(c, 12, FontWeight.w600, LiveTheme.onMedia))),
        if (recoverable)
          TextButton(
            onPressed: conn == LiveConnection.permissionDenied
                ? ctl.requestPermissions
                : ctl.connect,
            child: Text('إعادة',
                style: LiveTheme.t(c, 12, FontWeight.w800, LiveTheme.onMedia)),
          ),
      ]),
    );
  }
}

class LiveChatList extends ConsumerStatefulWidget {
  const LiveChatList({super.key});
  @override
  ConsumerState<LiveChatList> createState() => _LiveChatListState();
}

class _LiveChatListState extends ConsumerState<LiveChatList> {
  final _scroll = ScrollController();
  bool _old = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final o = _scroll.hasClients && _scroll.offset > 40;
      if (o != _old) setState(() => _old = o);
    });
  }

  @override
  void dispose() { _scroll.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext c) {
    final s = ref.watch(liveControllerProvider);
    final ctl = ref.read(liveControllerProvider.notifier);
    return Stack(children: [
      ListView.builder(
        controller: _scroll,
        reverse: true,
        itemCount: s.chat.length,
        itemBuilder: (_, i) {
          final e = s.chat[s.chat.length - 1 - i];
          final bodyColor = e.status == ChatStatus.failed
              ? LiveTheme.danger
              : e.status == ChatStatus.blocked
                  ? LiveTheme.onMediaSub
                  : LiveTheme.onMedia;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (e.kind != ChatKind.message) ...[
                Icon(_kindIcon(e.kind), size: 14, color: _kindColor(e.kind)),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: RichText(
                  text: TextSpan(children: [
                    TextSpan(
                      text: '${e.name}: ',
                      style: LiveTheme.t(c, 13, FontWeight.w800, LiveTheme.onMedia),
                    ),
                    TextSpan(text: e.text,
                        style: LiveTheme.t(c, 13, FontWeight.w500, bodyColor)),
                  ]),
                ),
              ),
              if (e.status == ChatStatus.sending)
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                      strokeWidth: 1.5, color: LiveTheme.onMediaSub),
                ),
              if (e.status == ChatStatus.failed)
                IconButton(
                  tooltip: 'إعادة الإرسال',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  onPressed: () => ctl.retryChat(e.id),
                  icon: const Icon(Icons.refresh, size: 16, color: LiveTheme.danger),
                ),
            ]),
          );
        },
      ),
      if (_old)
        Positioned(
          top: 0,
          right: 0,
          child: InkWell(
            onTap: () => _scroll.jumpTo(0),
            borderRadius: BorderRadius.circular(LiveTheme.rPill),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: LiveTheme.actionPrimary,
                borderRadius: BorderRadius.circular(LiveTheme.rPill),
              ),
              child: Text('رسائل جديدة',
                  style: LiveTheme.t(c, 11, FontWeight.w800, LiveTheme.onActionPrimary)),
            ),
          ),
        ),
    ]);
  }

  IconData _kindIcon(ChatKind k) => switch (k) {
        ChatKind.join => Icons.login,
        ChatKind.gift => Icons.card_giftcard,
        ChatKind.mod => Icons.shield,
        ChatKind.system => Icons.info_outline,
        ChatKind.message => Icons.chat_bubble_outline,
      };

  Color _kindColor(ChatKind k) => switch (k) {
        ChatKind.mod => LiveTheme.danger,
        ChatKind.gift => LiveTheme.onMedia,
        _ => LiveTheme.onMediaSub,
      };
}

class LiveComposer extends ConsumerStatefulWidget {
  const LiveComposer({super.key});
  @override
  ConsumerState<LiveComposer> createState() => _LiveComposerState();
}

class _LiveComposerState extends ConsumerState<LiveComposer> {
  final _t = TextEditingController();
  bool _sending = false;

  @override
  void dispose() { _t.dispose(); super.dispose(); }

  Future<void> _send() async {
    final t = _t.text.trim();
    if (t.isEmpty || _sending) return;
    setState(() => _sending = true);
    final res = await ref.read(liveControllerProvider.notifier).sendChat(t);
    if (!mounted) return;
    setState(() => _sending = false);
    switch (res) {
      case ChatSendResult.sent:
        _t.clear();
      case ChatSendResult.rateLimited:
        _notify('وضع بطيء: انتظر لحظة قبل الرسالة التالية.');
      case ChatSendResult.blockedWord:
        _notify('حُجبت الرسالة: تحتوي كلمة محظورة. عدّلها وأعد الإرسال.');
      case ChatSendResult.mutedOrBlocked:
        _notify('أنت مكتوم أو محظور في هذه الغرفة.');
    }
  }

  void _notify(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: LiveTheme.surfaceRaised,
        content: Text(m,
            style: LiveTheme.t(context, 12, FontWeight.w600, LiveTheme.onMedia)),
      ));

  @override
  Widget build(BuildContext c) {
    final slow = ref.watch(liveControllerProvider.select((s) => s.settings.slowMode));
    return Row(children: [
      Expanded(
        child: TextField(
          controller: _t,
          onSubmitted: (_) => _send(),
          style: LiveTheme.t(c, 14, FontWeight.w500, LiveTheme.onMedia),
          decoration: InputDecoration(
            hintText: slow ? 'وضع بطيء: رسالة كل 3 ثوانٍ' : 'قل شيئاً...',
            hintStyle: LiveTheme.t(c, 14, FontWeight.w500, LiveTheme.onMediaSub),
            filled: true,
            fillColor: LiveTheme.scrim,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LiveTheme.rPill),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      IconButton(
        tooltip: 'إرسال',
        onPressed: _sending ? null : _send,
        icon: _sending
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: LiveTheme.onMediaSub),
              )
            : const Icon(Icons.send, color: LiveTheme.onMedia),
      ),
    ]);
  }
}
