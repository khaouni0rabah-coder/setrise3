// §9.3 conversation rows + §12 thread.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/aurora/av_bubble.dart';
import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_motion.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_models.dart';
import '../core/date_seed.dart';
import '../core/date_store.dart';
import 'profile_detail_screen.dart';
import 'sheets.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});
  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final DateStore _s = DateStore.I;
  final _search = TextEditingController();
  String _q = '';
  bool _archivedView = false;

  @override
  void initState() { super.initState(); _s.addListener(_r); }
  void _r() { if (mounted) setState(() {}); }
  @override
  void dispose() { _s.removeListener(_r); _search.dispose(); super.dispose(); }

  void _openThread(DateMatch m) {
    _s.markSeen(m.id);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ThreadScreen(matchId: m.id)));
  }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final all = _archivedView ? _s.archived : _s.inbox;
    final rows = all.where((m) =>
        _q.isEmpty || m.profile.name.toLowerCase().contains(_q.toLowerCase())).toList();
    final fresh = _s.newMatches;

    return SafeArea(
      bottom: false,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(children: [
            Text('الرسائل', style: AvText.displayLarge.copyWith(color: c.textPrimary)),
            const Spacer(),
            AvPill(text: 'تجربة محلية', icon: Icons.science_outlined, tint: c.info),
            const SizedBox(width: AvSpace.s8),
            AvIconBtn(icon: _archivedView ? Icons.inbox : Icons.archive_outlined,
                onTap: () => setState(() => _archivedView = !_archivedView)),
          ]),
        ),
        if (fresh.isNotEmpty && !_archivedView)
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: AvScroll.bouncing,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: fresh.length,
              separatorBuilder: (_, __) => const SizedBox(width: AvSpace.s12),
              itemBuilder: (_, i) {
                final m = fresh[i];
                return GestureDetector(
                  onTap: () => _openThread(m),
                  child: SizedBox(width: 68,
                    child: Column(children: [
                      Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(shape: BoxShape.circle,
                            border: Border.all(color: c.like, width: 2)),
                        child: ClipOval(child: AvMedia(
                            seed: '${m.profile.id}_${m.profile.cover}',
                            glyph: m.profile.cover, glyphSize: 28)),
                      ),
                      const SizedBox(height: 6),
                      Text(m.profile.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: AvText.caption.copyWith(color: c.textPrimary)),
                    ])),
                );
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AvRadius.input),
              border: Border.all(color: c.divider, width: 1.5)),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _q = v),
              style: AvText.bodyMedium.copyWith(color: c.textPrimary),
              decoration: InputDecoration(
                hintText: 'ابحث في التطابقات',
                hintStyle: AvText.bodyMedium.copyWith(color: c.textSecondary),
                prefixIcon: Icon(Icons.search, size: 20, color: c.textSecondary),
                filled: true, fillColor: c.surface,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AvRadius.input),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? const AvEmpty(title: 'لا رسائل بعد',
                  body: 'ابدأ بالإعجاب في «اكتشف» أو بمكالمة لايف.')
              : AvScrollbar(
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 110),
                    itemCount: rows.length,
                    separatorBuilder: (_, __) => const SizedBox(height: AvSpace.s12),
                    itemBuilder: (_, i) => _ChatRow(
                      match: rows[i],
                      onOpen: () => _openThread(rows[i]),
                      onArchive: () => _s.archive(rows[i].id, !_archivedView),
                    ),
                  ),
                ),
        ),
      ]),
    );
  }
}

class _ChatRow extends StatefulWidget {
  final DateMatch match;
  final VoidCallback onOpen, onArchive;
  const _ChatRow({required this.match, required this.onOpen, required this.onArchive});
  @override
  State<_ChatRow> createState() => _ChatRowState();
}

class _ChatRowState extends State<_ChatRow> {
  double _dx = 0;
  bool _crossed = false;

  String _time(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return '${d.inMinutes} د';
    if (d.inHours < 24) return '${d.inHours} س';
    return '${d.inDays} ي';
  }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final m = widget.match;
    final unread = m.unread > 0;
    return LayoutBuilder(builder: (_, box) {
      final th = AvMotion.archiveThreshold(box.maxWidth);
      return GestureDetector(
        onTap: widget.onOpen,
        onHorizontalDragUpdate: (d) {
          setState(() => _dx = (_dx + d.delta.dx).clamp(-th * 1.4, 0.0).toDouble());
          if (!_crossed && _dx.abs() >= th) { _crossed = true; HapticFeedback.lightImpact(); }
        },
        onHorizontalDragEnd: (_) {
          if (_dx.abs() >= th) widget.onArchive();
          setState(() { _dx = 0; _crossed = false; });
        },
        child: Stack(children: [
          Positioned.fill(child: ColoredBox(color: c.surfaceVariant,
            child: Align(alignment: Alignment.centerRight,
              child: Padding(padding: const EdgeInsets.only(right: 16),
                child: Icon(Icons.archive_outlined, size: 20, color: c.textSecondary))))),
          Transform.translate(
            offset: Offset(_dx, 0),
            child: ColoredBox(color: c.surface,
              child: SizedBox(height: AvSize.rowChat,
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    Stack(children: [
                      SizedBox(width: AvSize.avatarChat, height: AvSize.avatarChat,
                        child: ClipOval(child: AvMedia(
                            seed: '${m.profile.id}_${m.profile.cover}',
                            glyph: m.profile.cover, glyphSize: 24))),
                      if (m.profile.online)
                        Positioned(right: 0, bottom: 0,
                          child: Container(width: 12, height: 12,
                            decoration: BoxDecoration(color: c.success, shape: BoxShape.circle,
                                border: Border.all(color: c.background, width: 2)))),
                    ]),
                    const SizedBox(width: AvSpace.s12),
                    Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m.profile.name,
                            style: AvText.titleMedium.copyWith(color: c.textPrimary)),
                        const SizedBox(height: 2),
                        Text(m.typing ? 'يكتب…' : (m.last?.text ?? 'تطابق جديد — ابدأ الحديث ✨'),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: AvText.bodyMedium.copyWith(
                            color: unread ? c.textPrimary : c.textSecondary,
                            fontWeight: unread ? FontWeight.w600 : FontWeight.w400)),
                      ])),
                    const SizedBox(width: AvSpace.s8),
                    Column(mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(_time(m.last?.at ?? m.at),
                            style: AvText.caption.copyWith(color: c.textSecondary)),
                        const SizedBox(height: 4),
                        if (unread)
                          Container(constraints: const BoxConstraints(minWidth: 20),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: c.primary,
                                borderRadius: BorderRadius.circular(999)),
                            child: Text(m.unread > 9 ? '9+' : '${m.unread}',
                                textAlign: TextAlign.center,
                                style: AvText.overline.copyWith(color: c.onPrimary))),
                      ]),
                  ]))))),
        ]),
      );
    });
  }
}

class ThreadScreen extends StatefulWidget {
  final String matchId;
  const ThreadScreen({super.key, required this.matchId});
  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final DateStore _s = DateStore.I;
  final _scroll = ScrollController();
  bool _showTimes = false;

  @override
  void initState() {
    super.initState();
    _s.addListener(_r);
    _s.markSeen(widget.matchId);
  }

  void _r() {
    if (mounted) setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() { _s.removeListener(_r); _scroll.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final m = _s.matchById(widget.matchId);
    if (m == null) {
      return Theme(data: Theme.of(context),
          child: Scaffold(backgroundColor: c.background,
              body: const AvEmpty(title: 'انتهت هذه المحادثة')));
    }
    final msgs = m.messages;

    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        backgroundColor: c.background,
        appBar: AppBar(
          leading: AvIconBtn(icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
          title: GestureDetector(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ProfileDetailScreen(profile: m.profile))),
            child: Row(children: [
              SizedBox(width: 32, height: 32,
                child: ClipOval(child: AvMedia(
                    seed: '${m.profile.id}_${m.profile.cover}',
                    glyph: m.profile.cover, glyphSize: 16))),
              const SizedBox(width: AvSpace.s8),
              Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.profile.name, style: AvText.username.copyWith(color: c.textPrimary)),
                  Text(m.profile.online ? 'متصل الآن' : 'غير متصل',
                      style: AvText.overline.copyWith(color: c.textSecondary)),
                ])),
            ]),
          ),
          actions: [
            AvIconBtn(icon: Icons.card_giftcard,
                onTap: () => avSheet(context, title: 'أرسل هدية',
                    subtitle: 'رصيدك ${_s.coins} عملة', heightFactor: 0.55,
                    child: DateGiftSheet(store: _s,
                        onSend: (g) => _s.sendGiftToMatch(m.id, g)))),
            AvIconBtn(icon: Icons.more_horiz,
                onTap: () => avSheet(context, title: 'خيارات', subtitle: m.profile.name,
                    heightFactor: 0.42,
                    child: ListView(children: [
                      AvRow(icon: Icons.archive_outlined, label: 'أرشفة المحادثة',
                          onTap: () {
                            Navigator.pop(context);
                            _s.archive(m.id, true);
                            Navigator.pop(context);
                          }),
                      AvRow(icon: Icons.link_off, label: 'إلغاء التطابق', destructive: true,
                          onTap: () {
                            Navigator.pop(context);
                            _s.unmatch(m.id);
                            Navigator.pop(context);
                          }),
                      AvRow(icon: Icons.shield_outlined, label: 'بلاغ وحظر', destructive: true,
                          onTap: () {
                            Navigator.pop(context);
                            avSheet(context, title: 'الأمان', heightFactor: 0.6,
                                child: DateSafetySheet(store: _s, targetId: m.profile.id));
                          }),
                    ]))),
          ],
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: c.info.withOpacity(0.08),
                borderRadius: AvRadius.r(AvRadius.shop),
                border: Border.all(color: c.info.withOpacity(0.25)),
              ),
              child: Text(
                'محادثة تجريبية: الرسائل والردود تُحاكى محلياً وليست متصلة بمستخدمين حقيقيين.',
                style: AvText.caption.copyWith(color: c.textSecondary),
              ),
            ),
          ),
          Expanded(
            child: msgs.isEmpty
                ? const AvEmpty(title: 'تطابق جديد ✨', body: 'ابدأ بسؤال جاهز بالأسفل.')
                : AvScrollbar(
                    controller: _scroll,
                    child: GestureDetector(
                      onTap: () => setState(() => _showTimes = !_showTimes),
                      child: ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(AvSpace.s16),
                        itemCount: msgs.length + (m.typing ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == msgs.length) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8, left: 4),
                              child: Align(alignment: Alignment.centerLeft, child: AvTypingDots()),
                            );
                          }
                          final msg = msgs[i];
                          final prevSame = i > 0 && msgs[i - 1].mine == msg.mine;
                          final nextSame = i < msgs.length - 1 && msgs[i + 1].mine == msg.mine;
                          final seenLast = msg.mine && msg.seen &&
                              (i == msgs.length - 1 || !msgs[i + 1].mine);
                          return Padding(
                            padding: EdgeInsets.only(top: i == 0 ? 0 : (prevSame ? 4.0 : 16.0)),
                            child: Column(
                              crossAxisAlignment: msg.mine
                                  ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                              children: [
                                if (msg.kind == MsgKind.system)
                                  Center(child: Text(msg.text,
                                      style: AvText.caption.copyWith(color: c.success)))
                                else
                                  AvBubble(text: msg.text, mine: msg.mine, lastOfGroup: !nextSame),
                                if (_showTimes && !nextSame)
                                  Padding(padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                                    child: Text(
                                      '${msg.at.hour.toString().padLeft(2, '0')}:${msg.at.minute.toString().padLeft(2, '0')}',
                                      style: AvText.caption.copyWith(color: c.textSecondary))),
                                if (seenLast)
                                  Padding(padding: const EdgeInsets.only(top: 4, right: 4),
                                    child: Text('Seen',
                                        style: AvText.caption.copyWith(color: c.textSecondary))),
                              ]),
                          );
                        },
                      ),
                    ),
                  ),
          ),
          AvInputBar(quick: dateIcebreakers.take(3).toList(),
              onSend: (t) => _s.sendMessage(m.id, t)),
        ]),
      ),
    );
  }
}
