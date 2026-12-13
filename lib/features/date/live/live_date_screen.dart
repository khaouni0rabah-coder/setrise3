// Azar-style live dating — Aurora tokens, shared profile/prefs/blocked/coins.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/aurora/av_bubble.dart';
import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_effects.dart';
import '../../../core/theme/aurora/av_motion.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_models.dart';
import '../core/date_seed.dart';
import '../core/date_store.dart';
import '../v2/matches_screen.dart';
import '../v2/sheets.dart';

enum _Phase { idle, searching, connecting, live, ended }

class LiveDateScreen extends StatefulWidget {
  final bool embedded;
  const LiveDateScreen({super.key, this.embedded = false});
  @override
  State<LiveDateScreen> createState() => _LiveDateScreenState();
}

class _LiveDateScreenState extends State<LiveDateScreen>
    with TickerProviderStateMixin {
  final DateStore _s = DateStore.I;
  final math.Random _rnd = math.Random();
  late final AnimationController _amb;
  bool _reduceMotion = false;
  bool _motionPreferenceKnown = false;

  _Phase _phase = _Phase.idle;
  DateProfile? _partner;
  Timer? _tick, _searchTick, _grace;
  int _token = 0, _seconds = 0, _searchSeconds = 0, _extensions = 0;
  bool _chat = false;
  bool _typing = false, _timeUp = false, _mutual = false;
  int _unread = 0, _lineIdx = 0, _pendingReplies = 0;
  final List<DateMsg> _msgs = [];
  final ValueNotifier<String?> _reaction = ValueNotifier(null);

  static const int _limit = 60;
  int get _remaining => math.max(0, _limit * (_extensions + 1) - _seconds);
  double get _bottomPad => widget.embedded ? 96 : 14;

  @override
  void initState() {
    super.initState();
    _amb = AnimationController(vsync: this, duration: const Duration(seconds: 12));
    _s.addListener(_r);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.of(context).disableAnimations;
    if (!_motionPreferenceKnown || reduce != _reduceMotion) {
      _motionPreferenceKnown = true;
      _reduceMotion = reduce;
    }
    _syncRadarAnimation();
  }

  // Animate the radar only while the search UI is visible. Keeping an
  // AnimationController running while idle/live wastes frames and battery.
  void _syncRadarAnimation() {
    if (!mounted) return;
    final shouldAnimate = !_reduceMotion &&
        (_phase == _Phase.searching || _phase == _Phase.connecting);
    if (shouldAnimate) {
      if (!_amb.isAnimating) _amb.repeat();
    } else if (_amb.isAnimating) {
      _amb.stop();
      _amb.value = 0;
    }
  }

  void _r() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    _s.removeListener(_r);
    _token++;
    _tick?.cancel(); _searchTick?.cancel(); _grace?.cancel();
    _amb.dispose(); _reaction.dispose();
    super.dispose();
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(m), duration: const Duration(milliseconds: 1500)));
  }

  List<DateProfile> get _pool => _s.pool.where((p) =>
      p.id != _s.me.id && !_s.blocked.contains(p.id) && _s.prefs.accepts(p)).toList();

  void _start() {
    _tick?.cancel(); _searchTick?.cancel(); _grace?.cancel();
    final token = ++_token;
    setState(() {
      _phase = _Phase.searching;
      _partner = null; _msgs.clear(); _unread = 0; _chat = false;
      _seconds = 0; _searchSeconds = 0; _extensions = 0;
      _timeUp = false; _mutual = false; _lineIdx = 0;
      _typing = false; _pendingReplies = 0;
    });
    _syncRadarAnimation();
    _searchTick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || token != _token) return;
      setState(() => _searchSeconds++);
    });
    Future<void>.delayed(Duration(milliseconds: 1200 + _rnd.nextInt(1200))).then((_) {
      if (!mounted || token != _token) return;
      _searchTick?.cancel();
      final pool = _pool;
      if (pool.isEmpty) {
        setState(() => _phase = _Phase.idle);
        _syncRadarAnimation();
        _toast('لا أحد مطابق للفلاتر — وسّع البحث');
        return;
      }
      final p = pool[_rnd.nextInt(pool.length)];
      setState(() { _partner = p; _phase = _Phase.connecting; });
      _syncRadarAnimation();
      Future<void>.delayed(const Duration(milliseconds: 850)).then((__) {
        if (!mounted || token != _token) return;
        _begin(p, token);
      });
    });
  }

  void _begin(DateProfile p, int token) {
    setState(() { _phase = _Phase.live; _seconds = 0; });
    _syncRadarAnimation();
    HapticFeedback.mediumImpact();
    final lines = liveReplyLines[p.id.hashCode.abs() % liveReplyLines.length];
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || token != _token) return;
      setState(() {
        _seconds++;
      });
      if (_seconds >= _limit * (_extensions + 1) && !_timeUp) {
        setState(() => _timeUp = true);
        _grace = Timer(const Duration(seconds: 10), () {
          if (!mounted || token != _token) return;
          _end();
        });
      }
    });
    Future<void>.delayed(const Duration(milliseconds: 2300)).then((_) {
      if (!mounted || token != _token || _phase != _Phase.live) return;
      _incoming(lines.first);
      _lineIdx = 1;
    });
  }

  void _incoming(String text) {
    setState(() {
      _msgs.add(DateMsg(id: 'p${DateTime.now().microsecondsSinceEpoch}',
          text: text, mine: false));
      if (!_chat) _unread++;
    });
  }

  void _send(String text) {
    if (_phase != _Phase.live || _partner == null || text.trim().isEmpty) return;
    final token = _token;
    final partnerId = _partner!.id;
    final lines = liveReplyLines[partnerId.hashCode.abs() % liveReplyLines.length];
    final reply = lines[_lineIdx % lines.length];
    _lineIdx++;
    _pendingReplies++;
    setState(() => _msgs.add(DateMsg(
        id: 'm${DateTime.now().microsecondsSinceEpoch}', text: text, mine: true)));
    Future<void>.delayed(const Duration(milliseconds: 500)).then((_) {
      if (!mounted || token != _token || _phase != _Phase.live || _partner?.id != partnerId) return;
      setState(() => _typing = true);
    });
    Future<void>.delayed(Duration(milliseconds: 1500 + _rnd.nextInt(800))).then((_) {
      if (!mounted || token != _token || _phase != _Phase.live || _partner?.id != partnerId) return;
      _msgs.add(DateMsg(
          id: 'p${DateTime.now().microsecondsSinceEpoch}', text: reply, mine: false));
      _pendingReplies = math.max(0, _pendingReplies - 1).toInt();
      _typing = _pendingReplies > 0;
      if (!_chat) _unread++;
      setState(() {});
    });
  }

  void _like() {
    if (_phase != _Phase.live || _partner == null || _mutual) return;
    HapticFeedback.heavyImpact();
    _reaction.value = '💗';
    setState(() {
      _mutual = true;
      _msgs.add(DateMsg(id: 's${DateTime.now().microsecondsSinceEpoch}',
          text: 'تطابق متبادل مع ${_partner!.name} 🎉', mine: false, kind: MsgKind.system));
    });
  }

  void _openMatchChat() {
    final p = _partner;
    if (p == null) return;
    final m = _s.createLiveMatch(p);
    _end(matched: true);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ThreadScreen(matchId: m.id)));
  }

  void _skip() { _end(); _start(); }

  void _cancelSearch() {
    _searchTick?.cancel();
    _tick?.cancel();
    _grace?.cancel();
    _token++;
    setState(() {
      _phase = _Phase.idle;
      _partner = null;
      _chat = false;
      _typing = false;
      _pendingReplies = 0;
      _timeUp = false;
    });
    _syncRadarAnimation();
  }

  void _end({bool matched = false}) {
    _tick?.cancel();
    _searchTick?.cancel();
    _grace?.cancel();
    _token++;
    if (_phase == _Phase.live) _s.registerLive(seconds: _seconds, matched: matched || _mutual);
    setState(() {
      _phase = _Phase.ended;
      _chat = false;
      _timeUp = false;
      _typing = false;
      _pendingReplies = 0;
    });
    _syncRadarAnimation();
  }

  void _gift(DateGift g) {
    if (_phase != _Phase.live || _partner == null) return;
    if (!_s.spendCoins(g.cost)) { _toast('رصيدك لا يكفي لـ${g.name}'); return; }
    final token = _token;
    final partnerId = _partner!.id;
    _reaction.value = g.emoji;
    setState(() => _msgs.add(DateMsg(id: 'g${DateTime.now().microsecondsSinceEpoch}',
        text: 'أرسلت ${g.emoji} ${g.name}', mine: true, kind: MsgKind.gift)));
    Future<void>.delayed(const Duration(milliseconds: 1200)).then((_) {
      if (!mounted || token != _token || _phase != _Phase.live || _partner?.id != partnerId) return;
      _incoming('شكراً على ${g.name} ${g.emoji}!');
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final size = MediaQuery.of(context).size;
    final body = Stack(children: [
      Positioned.fill(child: _stage(c)),
      if (_phase == _Phase.idle) Positioned.fill(child: _idle(c)),
      if (_phase == _Phase.searching || _phase == _Phase.connecting)
        Positioned.fill(child: _searching(c)),
      if (_phase == _Phase.ended) Positioned.fill(child: _ended(c)),
      if (_phase == _Phase.live) Positioned.fill(child: _gestures(c, size)),
      if (_phase == _Phase.live) _selfPreview(c),
      Positioned.fill(child: _Reactions(bus: _reaction,
          tint: AvFx.likeBurst(c, _partner?.id ?? 'live'))),
      SafeArea(bottom: false, child: _hud(c)),
      if (_chat && _phase == _Phase.live)
        Positioned(left: 0, right: 0, bottom: 0,
            height: size.height * 0.54, child: _chatPanel(c)),
      if (!_chat)
        Align(alignment: Alignment.bottomCenter,
          child: SafeArea(top: false,
            child: Padding(padding: EdgeInsets.only(bottom: _bottomPad), child: _dock(c)))),
      if (_mutual && _phase == _Phase.live && _partner != null)
        Positioned.fill(child: _matchOverlay(c)),
    ]);

    if (widget.embedded) return body;
    return Theme(
      data: Theme.of(context),
      child: WillPopScope(
        onWillPop: () async {
          if (_chat) { setState(() => _chat = false); return false; }
          if (_phase == _Phase.live) { _end(); return false; }
          if (_phase == _Phase.searching || _phase == _Phase.connecting) {
            _cancelSearch();
            return true;
          }
          return true;
        },
        child: Scaffold(backgroundColor: c.background, body: body),
      ),
    );
  }

  Widget _stage(AvPalette c) {
    final p = _partner;
    return DecoratedBox(
        decoration: BoxDecoration(gradient: AvFx.mediaArt(p?.id ?? 'live_idle')),
        child: Stack(fit: StackFit.expand, children: [
          if (p != null && _phase == _Phase.live)
            Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.92, end: 1.0),
                duration: MediaQuery.of(context).disableAnimations
                    ? Duration.zero : AvMotion.emphasized,
                curve: AvMotion.emphasizedCurve,
                builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                child: Container(
                  width: 180, height: 180,
                  decoration: BoxDecoration(shape: BoxShape.circle,
                    border: Border.all(color: c.secondary, width: 2),
                    boxShadow: [BoxShadow(color: c.secondary.withOpacity(0.16), blurRadius: 32)]),
                  child: Center(child: Text(p.cover, style: const TextStyle(fontSize: 84))),
                ),
              ),
              const SizedBox(height: AvSpace.s16),
              Text('صورة ملف تجريبي — لا يوجد بث فيديو فعلي',
                  textAlign: TextAlign.center,
                  style: AvText.caption.copyWith(color: Colors.white)),
              const SizedBox(height: AvSpace.s12),
              Wrap(spacing: 6, alignment: WrapAlignment.center,
                  children: p.interests.take(3).map((i) => AvPill(text: i)).toList()),
            ])),
          IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
              gradient: AvFx.mediaScrim(p?.id ?? 'live_idle')))),
        ]),
      );
  }

  Widget _idle(AvPalette c) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 110, 20, 190 + _bottomPad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AvPill(text: 'معاينة محلية', icon: Icons.science_outlined, tint: c.info),
          const SizedBox(height: AvSpace.s16),
          Text('مواعدة لايف', style: AvText.displayLarge.copyWith(color: Colors.white)),
          const SizedBox(height: AvSpace.s8),
          Text('معاينة تفاعلية محلية لتجربة المواعدة. لا يوجد اتصال فيديو أو صوت أو مستخدمون حقيقيون في هذه النسخة؛ الملفات والردود تجريبية فقط.',
              style: AvText.bodyLarge.copyWith(color: Colors.white.withOpacity(0.9))),
          const SizedBox(height: AvSpace.s24),
          Row(children: [
            _kpi(c, '${_pool.length}', 'ملفات تجريبية'),
            const SizedBox(width: AvSpace.s12),
            _kpi(c, '${_s.liveSessions}', 'معايناتك'),
            const SizedBox(width: AvSpace.s12),
            _kpi(c, '${_s.liveMatches}', 'تفاعلات متبادلة'),
          ]),
          const SizedBox(height: AvSpace.s8),
          Text('الإحصاءات والنتائج محلية ومؤقتة داخل الجلسة.',
              style: AvText.overline.copyWith(color: Colors.white70)),
          const SizedBox(height: AvSpace.s24),
          AvButton(label: 'ابدأ المعاينة', icon: Icons.play_arrow_rounded, onTap: _start),
          const SizedBox(height: AvSpace.s12),
          AvButton(label: 'الفلاتر — ${_s.prefs.summary}', icon: Icons.tune, filled: false,
              onTap: () => avSheet(context, title: 'فلاتر الاكتشاف',
                  subtitle: '${_pool.length} مطابق', child: DateFiltersSheet(store: _s))),
        ]),
      );

  Widget _kpi(AvPalette c, String v, String l) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(color: c.surface.withOpacity(0.72),
            borderRadius: AvRadius.r(AvRadius.shop),
            border: Border.all(color: AvColors.hairline(c))),
          child: Column(children: [
            Text(v, style: AvText.titleLarge.copyWith(color: c.textPrimary)),
            Text(l, style: AvText.overline.copyWith(color: c.textSecondary)),
          ]),
        ),
      );

  Widget _searching(AvPalette c) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox(width: 220, height: 220,
            child: AnimatedBuilder(animation: _amb,
                builder: (_, __) => CustomPaint(painter: _Radar(_amb.value, c)))),
          const SizedBox(height: AvSpace.s24),
          Text(_phase == _Phase.connecting
              ? 'تحميل ملف تجريبي…' : 'نبحث ضمن ملفات تجريبية محلية…',
              style: AvText.titleLarge.copyWith(color: Colors.white)),
          const SizedBox(height: AvSpace.s8),
          Text('بحث محلي تجريبي • $_searchSeconds ثانية • ${_pool.length} ملف مطابق • ${_s.prefs.summary}',
              textAlign: TextAlign.center,
              style: AvText.caption.copyWith(color: Colors.white70)),
          const SizedBox(height: AvSpace.s20),
          AvButton(label: 'إلغاء', filled: false, small: true, onTap: _cancelSearch),
        ]),
      );

  Widget _ended(AvPalette c) => Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(AvSpace.s24),
          decoration: BoxDecoration(color: c.surface, borderRadius: AvRadius.r(AvRadius.cardLarge),
            border: Border.all(color: AvColors.hairline(c)), boxShadow: AvFx.elevation1(c)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('انتهت المعاينة', style: AvText.titleLarge.copyWith(color: c.textPrimary)),
            const SizedBox(height: AvSpace.s16),
            Row(children: [
              _kpi(c, '${_seconds}s', 'المدة'),
              const SizedBox(width: AvSpace.s8),
              _kpi(c, '${_msgs.length}', 'رسائل'),
              const SizedBox(width: AvSpace.s8),
              _kpi(c, _mutual ? 'نعم' : 'لا', 'تطابق تجريبي'),
            ]),
            const SizedBox(height: AvSpace.s20),
            if (_mutual && _partner != null)
              AvButton(label: 'افتح المحادثة', icon: Icons.chat, onTap: _openMatchChat),
            const SizedBox(height: AvSpace.s12),
            AvButton(label: 'معاينة جديدة', icon: Icons.refresh, filled: false, onTap: _start),
            const SizedBox(height: AvSpace.s8),
            TextButton(
              onPressed: () {
                if (widget.embedded) { setState(() => _phase = _Phase.idle); }
                else { Navigator.pop(context); }
              },
              child: Text('خروج', style: AvText.button.copyWith(color: c.textSecondary))),
          ]),
        ),
      );

  Widget _gestures(AvPalette c, Size size) {
    double dx = 0;
    return StatefulBuilder(builder: (_, setInner) => GestureDetector(
          behavior: HitTestBehavior.translucent,
          onDoubleTap: _like,
          onHorizontalDragUpdate: (d) => setInner(() => dx += d.delta.dx),
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            final th = AvMotion.deckThreshold(size.width);
            if (dx < -th || v < -AvMotion.deckVelocity) {
              HapticFeedback.mediumImpact(); _skip();
            } else if (dx > th || v > AvMotion.deckVelocity) {
              _like();
            }
            setInner(() => dx = 0);
          },
          child: Stack(children: [
            if (dx.abs() > AvMotion.stampStart)
              Positioned.fill(child: IgnorePointer(child: ColoredBox(
                color: (dx > 0 ? c.like : c.error).withOpacity(0.12),
                child: Align(
                  alignment: dx > 0 ? Alignment.centerLeft : Alignment.centerRight,
                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(dx > 0 ? 'LIKE' : 'NOPE',
                        style: AvText.displayLarge.copyWith(color: dx > 0 ? c.like : c.error))),
                )))),
          ]),
        ));
  }

  Widget _selfPreview(AvPalette c) => Positioned(
        right: 14,
        top: MediaQuery.of(context).padding.top + 110,
        child: Container(
          width: 100, height: 140,
          decoration: BoxDecoration(borderRadius: AvRadius.r(AvRadius.shop),
            border: Border.all(color: c.divider, width: 1.4),
            boxShadow: AvFx.elevation1(c)),
          child: ClipRRect(
            borderRadius: AvRadius.r(AvRadius.shop - 1),
            child: Stack(fit: StackFit.expand, children: [
              AvMedia(seed: 'me_${_s.me.cover}', glyph: _s.me.cover, glyphSize: 36),
              ColoredBox(color: c.background.withOpacity(0.62),
                child: Center(child: Text('صورة ملفك\nليست كاميرا', textAlign: TextAlign.center,
                    style: AvText.overline.copyWith(color: Colors.white)))),
              Positioned(left: 6, right: 6, bottom: 6,
                child: Text(_s.me.name, textAlign: TextAlign.center,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: AvText.overline.copyWith(color: Colors.white))),
            ]),
          ),
        ),
      );

  Widget _hud(AvPalette c) {
    final p = _partner;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Column(children: [
        Row(children: [
          AvIconBtn(icon: Icons.close, onTap: () {
            if (_phase == _Phase.live) {
              _end();
            } else if (_phase == _Phase.searching || _phase == _Phase.connecting) {
              _cancelSearch();
              if (!widget.embedded) Navigator.pop(context);
            } else if (widget.embedded) {
              _cancelSearch();
            } else {
              Navigator.pop(context);
            }
          }),
          const SizedBox(width: AvSpace.s8),
          if (p != null && _phase == _Phase.live)
            Expanded(child: AvPill(
              text: 'ملف تجريبي · ${p.cover} ${p.name}، ${p.age} • ${p.flag} ${p.city}',
              icon: p.verified ? Icons.verified : null, tint: Colors.white))
          else const Spacer(),
          const SizedBox(width: AvSpace.s8),
          AvIconBtn(icon: Icons.shield_outlined,
              onTap: () => avSheet(context, title: 'الأمان',
                  subtitle: p?.name ?? 'مركز الأمان', heightFactor: 0.65,
                  child: DateSafetySheet(store: _s, targetId: p?.id))),
        ]),
        const SizedBox(height: AvSpace.s8),
        Row(children: [
          if (_phase == _Phase.live) ...[
            AvPill(text: 'معاينة • ${_remaining}s', icon: Icons.science_outlined, tint: c.info),
            const SizedBox(width: AvSpace.s8),
            AvPill(text: 'صوت/فيديو غير متصل', icon: Icons.videocam_off, tint: c.warning),
          ],
          const Spacer(),
          GestureDetector(
            onTap: () => avSheet(context, title: 'العملات',
                subtitle: 'رصيدك ${_s.coins} عملة', heightFactor: 0.55,
                child: DateGiftSheet(store: _s)),
            child: AvPill(text: '${_s.coins}', icon: Icons.monetization_on, tint: c.warning)),
        ]),
        if (_timeUp) ...[
          const SizedBox(height: AvSpace.s8),
          Container(
            padding: const EdgeInsets.all(AvSpace.s12),
            decoration: BoxDecoration(color: c.surface.withOpacity(0.9),
              borderRadius: AvRadius.r(AvRadius.shop), border: Border.all(color: c.warning)),
            child: Row(children: [
              Icon(Icons.timer_off, size: 18, color: c.warning),
              const SizedBox(width: AvSpace.s8),
              Expanded(child: Text('انتهى الوقت — تُغلق خلال ثوانٍ',
                  style: AvText.caption.copyWith(color: c.textPrimary))),
              TextButton(
                onPressed: () {
                  _grace?.cancel();
                  setState(() { _extensions++; _timeUp = false; });
                },
                child: Text('+60s', style: AvText.button.copyWith(color: c.success))),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _dock(AvPalette c) {
    final live = _phase == _Phase.live;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Tooltip(message: 'الكاميرا غير متصلة في المعاينة',
            child: AvIconBtn(icon: Icons.cameraswitch, size: 20,
                tint: c.textSecondary, onTap: null)),
          AvIconBtn(icon: Icons.favorite, size: 20, tint: c.like, onTap: live ? _like : null),
          AvIconBtn(icon: Icons.call_end, size: 20, tint: c.error,
              onTap: live ? () => _end() : null),
        ]),
        const SizedBox(height: AvSpace.s8),
        Padding(
          padding: const EdgeInsets.only(bottom: AvSpace.s8),
          child: Text('الكاميرا والميكروفون غير موصولين في وضع المعاينة.',
              style: AvText.overline.copyWith(color: c.textSecondary)),
        ),
        Row(children: [
          Tooltip(message: 'الميكروفون غير متصل في المعاينة',
            child: AvIconBtn(icon: Icons.mic_off, tint: c.textSecondary, onTap: null)),
          Tooltip(message: 'الكاميرا غير متصلة في المعاينة',
            child: AvIconBtn(icon: Icons.videocam_off, tint: c.textSecondary, onTap: null)),
          const SizedBox(width: AvSpace.s4),
          Expanded(child: AvButton(label: live ? 'التالي' : 'ابدأ المعاينة',
              icon: Icons.skip_next, onTap: live ? _skip : _start)),
          const SizedBox(width: AvSpace.s8),
          AvIconBtn(icon: Icons.chat_bubble_outline,
              badge: _unread == 0 ? null : '$_unread',
              onTap: live ? () => setState(() { _chat = true; _unread = 0; }) : null),
          AvIconBtn(icon: Icons.card_giftcard, tint: c.warning,
              onTap: live ? () => avSheet(context, title: 'أرسل هدية',
                  subtitle: 'رصيدك ${_s.coins} عملة', heightFactor: 0.55,
                  child: DateGiftSheet(store: _s, onSend: _gift)) : null),
        ]),
      ]),
    );
  }

  Widget _chatPanel(AvPalette c) => AvFx.sheetGlass(c,
        Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 4, 4),
            child: Row(children: [
              Text('دردشة تجريبية مع ${_partner?.name ?? ''}',
                  style: AvText.titleMedium.copyWith(color: c.textPrimary)),
              const Spacer(),
              if (_typing) const AvTypingDots(),
              AvIconBtn(icon: Icons.keyboard_arrow_down,
                  onTap: () => setState(() => _chat = false)),
            ]),
          ),
          Expanded(
            child: _msgs.isEmpty
                ? const AvEmpty(title: 'ابدأ الحديث', body: 'اختر سؤالاً جاهزاً بالأسفل.')
                : AvScrollbar(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: _msgs.length,
                      itemBuilder: (_, i) {
                        final m = _msgs[i];
                        if (m.kind == MsgKind.system) {
                          return Padding(padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Center(child: Text(m.text,
                                style: AvText.caption.copyWith(color: c.success))));
                        }
                        return Padding(padding: const EdgeInsets.only(top: 4),
                            child: AvBubble(text: m.text, mine: m.mine));
                      },
                    ),
                  ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
            child: Text('الرسائل والردود محلية ولا تصل إلى مستخدم حقيقي.',
                style: AvText.overline.copyWith(color: c.textSecondary))),
          AvInputBar(quick: dateIcebreakers.take(3).toList(), onSend: _send),
        ]),
      );

  Widget _matchOverlay(AvPalette c) => ColoredBox(
        color: Colors.black.withOpacity(0.55),
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            padding: const EdgeInsets.all(AvSpace.s24),
            decoration: BoxDecoration(color: c.surface,
              borderRadius: AvRadius.r(AvRadius.cardLarge),
              border: Border.all(color: c.like, width: 1.5), boxShadow: AvFx.elevation2(c)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(_s.me.cover, style: const TextStyle(fontSize: 44)),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('💗', style: TextStyle(fontSize: 24))),
                Text(_partner!.cover, style: const TextStyle(fontSize: 44)),
              ]),
              const SizedBox(height: AvSpace.s16),
              Text('تطابق تجريبي!', style: AvText.displayLarge.copyWith(color: c.textPrimary)),
              const SizedBox(height: 6),
              Text('تفاعل متبادل داخل المعاينة المحلية مع ${_partner!.name}.',
                  style: AvText.bodyMedium.copyWith(color: c.textSecondary)),
              const SizedBox(height: AvSpace.s20),
              AvButton(label: 'افتح المحادثة', icon: Icons.chat, onTap: _openMatchChat),
              const SizedBox(height: AvSpace.s8),
              TextButton(onPressed: () => setState(() => _mutual = false),
                  child: Text('متابعة المكالمة',
                      style: AvText.button.copyWith(color: c.textSecondary))),
            ]),
          ),
        ),
      );
}

class _Radar extends CustomPainter {
  final double t;
  final AvPalette c;
  _Radar(this.t, this.c);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(center, r * i / 4,
          Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = c.divider);
    }
    canvas.drawCircle(center, r, Paint()..shader = SweepGradient(
      colors: [c.primary.withOpacity(0), c.secondary.withOpacity(0.45), c.primary.withOpacity(0)],
      stops: const [0.0, 0.8, 1.0],
      transform: GradientRotation(t * 2 * math.pi),
    ).createShader(Rect.fromCircle(center: center, radius: r)));
    final rnd = math.Random(9);
    for (var i = 0; i < 8; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final rad = r * (0.25 + rnd.nextDouble() * 0.7);
      final delta = (t * 2 * math.pi - a) % (math.pi * 2);
      final glow = delta < 0.9 ? 1 - delta / 0.9 : 0.0;
      canvas.drawCircle(
          Offset(center.dx + math.cos(a) * rad, center.dy + math.sin(a) * rad),
          3 + glow * 3, Paint()..color = Color.lerp(c.divider, c.success, glow)!);
    }
  }

  @override
  bool shouldRepaint(covariant _Radar old) => old.t != t;
}

class _Reactions extends StatefulWidget {
  final ValueNotifier<String?> bus;
  final Color tint;
  const _Reactions({required this.bus, required this.tint});
  @override
  State<_Reactions> createState() => _ReactionsState();
}

class _ReactionsState extends State<_Reactions> with TickerProviderStateMixin {
  final List<_Float> _items = [];
  final math.Random _rnd = math.Random();

  @override
  void initState() { super.initState(); widget.bus.addListener(_on); }

  void _on() {
    final e = widget.bus.value;
    if (e == null || !mounted || MediaQuery.of(context).disableAnimations) return;
    final ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
    final f = _Float(e, ctrl, 0.2 + _rnd.nextDouble() * 0.6);
    setState(() => _items.add(f));
    ctrl.forward().whenComplete(() {
      if (!mounted) { ctrl.dispose(); return; }
      setState(() => _items.remove(f));
      ctrl.dispose();
    });
  }

  @override
  void dispose() {
    widget.bus.removeListener(_on);
    for (final f in _items) { f.ctrl.dispose(); }
    _items.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    return IgnorePointer(
      child: LayoutBuilder(builder: (_, box) => Stack(
        children: _items.map((f) => AnimatedBuilder(
          animation: f.ctrl,
          builder: (_, __) {
            final t = Curves.easeOutCubic.transform(f.ctrl.value);
            final fade = f.ctrl.value < 0.75 ? 1.0 : (1 - (f.ctrl.value - 0.75) / 0.25);
            return Positioned(
              left: box.maxWidth * f.x + math.sin(t * math.pi * 2) * 14,
              bottom: 150 + t * box.maxHeight * 0.5,
              child: Opacity(
                opacity: fade < 0 ? 0 : fade,
                child: Transform.scale(scale: 0.7 + t * 0.8,
                  child: Text(f.emoji, style: TextStyle(fontSize: 32,
                      shadows: [Shadow(color: widget.tint, blurRadius: 18)]))),
              ),
            );
          },
        )).toList(),
      )),
    );
  }
}

class _Float {
  final String emoji;
  final AnimationController ctrl;
  final double x;
  _Float(this.emoji, this.ctrl, this.x);
}
