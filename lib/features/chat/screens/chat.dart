// lib/features/chat/screens/chat.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_physics.dart';
import '../models/models.dart';
import '../services/chat_service.dart';
import '../widgets/bubble.dart';
import '../widgets/input.dart';
import '../widgets/reply_bar.dart';
import '../widgets/options_sheet.dart';
import '../widgets/app_bar.dart';
import 'call.dart';
import 'profile.dart';
import 'group_info.dart';
import 'channel_info.dart';
import 'starred_messages.dart';
import 'schedule_message.dart';
import 'disappearing_timer.dart';
import 'wallpaper.dart';
import 'export_chat.dart';
import 'chat_settings.dart';

class ChatScreen extends StatefulWidget {
  final Conversation conversation;
  const ChatScreen({super.key, required this.conversation});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scroll = ScrollController();
  final _textCtrl = TextEditingController();
  final _focus = FocusNode();
  final ChatService _chatService = ChatService();
  List<Message> _msgs = <Message>[];
  Message? _replyTo;
  bool _showScrollBtn = false;
  bool _loadingMessages = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _scroll.addListener(() {
      if (!_scroll.hasClients || !mounted) return;
      final shouldShow = _scroll.position.pixels <
          _scroll.position.maxScrollExtent - 400;
      // Rebuild only when visibility changes, not on every scroll pixel.
      if (shouldShow != _showScrollBtn) {
        setState(() => _showScrollBtn = shouldShow);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _textCtrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    try {
      final stored = await _chatService.fetchMessages(widget.conversation.id);
      if (!mounted) return;
      setState(() {
        _msgs = stored;
        _loadingMessages = false;
      });
      _scrollToBottom();
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadingMessages = false);
      _snack('تعذر قراءة الرسائل المحلية: $error');
    }
  }

  Future<void> _persistMessages() async {
    try {
      await _chatService.saveMessages(widget.conversation.id, _msgs);
    } catch (error) {
      if (mounted) _snack('تعذر حفظ الرسائل على هذا الجهاز: $error');
    }
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    final msg = Message(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'me',
      type: MsgType.text,
      text: text.trim(),
      replyTo: _replyTo,
      status: MsgStatus.sent,
      createdAt: DateTime.now(),
    );
    setState(() {
      _msgs.add(msg);
      _textCtrl.clear();
      _replyTo = null;
    });
    unawaited(_persistMessages());
    HapticFeedback.lightImpact();
    _scrollToBottom();
  }

  void _sendMedia(MsgType type) {
    _snack(
      'إرسال الصور والفيديو والملفات يحتاج خدمة رفع ومزامنة غير متصلة حالياً. لم تُرسل أي وسائط.',
    );
  }

  void _react(Message msg, String emoji) {
    final idx = _msgs.indexWhere((m) => m.id == msg.id);
    if (idx == -1) return;
    final existing = _msgs[idx].reactions;
    final emojiIdx = existing.indexWhere((r) => r.emoji == emoji);
    List<Reaction> updated;
    if (emojiIdx != -1) {
      final r = existing[emojiIdx];
      updated = List<Reaction>.from(existing);
      if (r.mine) {
        updated.removeAt(emojiIdx);
      } else {
        updated[emojiIdx] =
            Reaction(emoji: emoji, count: r.count + 1, mine: true);
      }
    } else {
      updated = [...existing, Reaction(emoji: emoji, count: 1, mine: true)];
    }
    setState(() => _msgs[idx] = _msgs[idx].copyWith(reactions: updated));
    unawaited(_persistMessages());
  }

  void _delete(Message msg) {
    final idx = _msgs.indexWhere((m) => m.id == msg.id);
    if (idx != -1) {
      setState(() => _msgs.removeAt(idx));
      unawaited(_persistMessages());
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _openInfo() {
    final c = widget.conversation;
    final Widget page = c.isGroup
        ? GroupInfoScreen(conversation: c)
        : c.isChannel
            ? ChannelInfoScreen(conversation: c)
            : ProfileScreen(user: c.user);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _toggleStar(Message m) {
    final idx = _msgs.indexWhere((x) => x.id == m.id);
    if (idx == -1) return;
    setState(() => _msgs[idx] = _msgs[idx].copyWith(isStarred: !_msgs[idx].isStarred));
    unawaited(_persistMessages());
  }

  Future<void> _edit(Message message) async {
    if (!message.isMe || message.type != MsgType.text) {
      _snack('يمكن تعديل رسائلك النصية فقط.');
      return;
    }
    final controller = TextEditingController(text: message.text ?? '');
    final updatedText = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تعديل الرسالة'),
        content: TextField(controller: controller, autofocus: true, maxLines: 4),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updatedText == null || updatedText.isEmpty || !mounted) return;
    final index = _msgs.indexWhere((item) => item.id == message.id);
    if (index == -1) return;
    setState(() => _msgs[index] = _msgs[index].copyWith(text: updatedText));
    unawaited(_persistMessages());
  }

  void _onMenu(String v) {
    Widget? page;
    switch (v) {
      case 'info':
        _openInfo();
        return;
      case 'starred':
        page = StarredScreen(starred: _msgs.where((m) => m.isStarred).toList());
        break;
      case 'schedule':
        _snack('جدولة الرسائل غير متصلة. لم يتم حفظ أو جدولة أي رسالة.');
        return;
      case 'timer':
        _snack('مؤقت اختفاء الرسائل غير مطبّق حالياً؛ الرسائل لا تُحذف تلقائياً.');
        return;
      case 'wallpaper':
        page = const WallpaperScreen();
        break;
      case 'export':
        page = ExportChatScreen(messages: List<Message>.unmodifiable(_msgs));
        break;
      case 'settings':
        page = const ChatSettingsScreen();
        break;
    }
    if (page != null) {
      final p = page;
      Navigator.push(context, MaterialPageRoute(builder: (_) => p));
    }
  }

  void _scrollToBottom() {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
          curve: AuroraMotion.standardCurve,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── شريط علوي مخصص (بدون AppBar) ──
            GestureDetector(
              onTap: _openInfo,
              child: ChatAppBar(
                title: widget.conversation.displayName,
                subtitle: widget.conversation.user.lastSeenText,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: Icon(Icons.call_rounded, color: colors.secondary),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CallScreen(
                            user: widget.conversation.user, isVideo: false),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.videocam_rounded, color: colors.secondary),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CallScreen(
                            user: widget.conversation.user, isVideo: true),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert_rounded, color: colors.textPrimary),
                    color: colors.surface,
                    onSelected: _onMenu,
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'info', child: Text('معلومات')),
                      PopupMenuItem(value: 'starred', child: Text('الرسائل المميزة')),
                      PopupMenuItem(value: 'schedule', child: Text('جدولة رسالة')),
                      PopupMenuItem(value: 'timer', child: Text('مؤقت الاختفاء')),
                      PopupMenuItem(value: 'wallpaper', child: Text('الخلفية')),
                      PopupMenuItem(value: 'export', child: Text('تصدير المحادثة')),
                      PopupMenuItem(value: 'settings', child: Text('إعدادات')),
                    ],
                  ),
                ],
              ),
            ),

            // ── قائمة الرسائل ──
            Expanded(
              child: Stack(
                children: [
                  if (_loadingMessages)
                    const Center(child: CircularProgressIndicator())
                  else if (_msgs.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chat_bubble_outline, size: 42, color: colors.textSecondary),
                            const SizedBox(height: 12),
                            Text('ابدأ المحادثة برسالة جديدة', style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text('تُحفظ الرسائل النصية محلياً على هذا الجهاز فقط؛ لا يوجد مزامنة مع الطرف الآخر حالياً.', textAlign: TextAlign.center, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      controller: _scroll,
                      physics: const AuroraBouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _msgs.length,
                      itemBuilder: (ctx, i) => MessageBubble(
                        message: _msgs[i],
                        onLongPress: (m) => OptionsSheet.show(
                          context,
                          message: m,
                          onReact: (e) => _react(m, e),
                          onReply: () => setState(() => _replyTo = m),
                          onCopy: () {
                            Clipboard.setData(ClipboardData(text: m.text ?? ''));
                            _snack('تم النسخ');
                          },
                          onDeleteForAll: () => _delete(m),
                          onDeleteForMe: () => _delete(m),
                          onEdit: () => _edit(m),
                          onPin: () => _toggleStar(m),
                        ),
                        onReact: _react,
                      ),
                    ),
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: IgnorePointer(
                      ignoring: !_showScrollBtn,
                      child: AnimatedScale(
                        scale: _showScrollBtn ? 1 : 0.82,
                        duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
                        curve: AuroraMotion.microCurve,
                        child: AnimatedOpacity(
                          opacity: _showScrollBtn ? 1 : 0,
                          duration: reduceMotion ? Duration.zero : AuroraMotion.micro,
                          child: Material(
                            color: colors.surface,
                            shape: const CircleBorder(),
                            elevation: 3,
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: _scrollToBottom,
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: colors.secondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── شريط الرد على رسالة ──
            if (_replyTo != null)
              ReplyBar(
                replyTo: _replyTo!,
                onCancel: () => setState(() => _replyTo = null),
              ),

            // ── شريط الإدخال ──
            InputBar(
              controller: _textCtrl,
              focus: _focus,
              onSend: _send,
              onMedia: _sendMedia,
            ),
          ],
        ),
      ),
    );
  }
}
