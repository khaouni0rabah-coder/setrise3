import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/live_audio_room_model.dart';
import '../models/speaker_model.dart';
import '../widgets/mic_queue_sheet.dart';
import '../../user/screens/user_preview_sheet.dart';

class LiveAudioRoomScreen extends StatefulWidget {
  final LiveAudioRoomModel room;
  final bool isHost;
  const LiveAudioRoomScreen(
      {super.key, required this.room, this.isHost = false});
  @override
  State<LiveAudioRoomScreen> createState() => _LiveAudioRoomScreenState();
}

class _LiveAudioRoomScreenState extends State<LiveAudioRoomScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200));
  bool _hand = false, _micOn = true;
  late final List<SpeakerModel> _speakers = List.of(widget.room.speakers);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.of(context).disableAnimations ? _pulse.stop() : _pulse.repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Widget _seat(String id, String name, String avatar,
          {bool muted = false, bool speaking = false}) =>
      GestureDetector(
        onTap: () => showUserPreviewSheet(context,
            userId: id, userName: name, username: '@$name'),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox.square(
            dimension: 72,
            child: Stack(alignment: Alignment.center, children: [
              if (speaking && !muted)
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, __) => Container(
                    width: 56 + 16 * _pulse.value,
                    height: 56 + 16 * _pulse.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          width: 2,
                          color: Colors.white
                              .withValues(alpha: 1 - _pulse.value)),
                    ),
                  ),
                ),
              CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white12,
                  child: Text(avatar, style: const TextStyle(fontSize: 26))),
              if (muted)
                const PositionedDirectional(
                  end: 4,
                  bottom: 4,
                  child: Icon(Icons.mic_off, size: 16, color: Colors.white),
                ),
            ]),
          ),
          Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(room.title, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: Column(children: [
          const Text('معاينة محلية، لا يوجد صوت حقيقي',
              style: TextStyle(color: Colors.white60, fontSize: 11)),
          const SizedBox(height: 16),
          _seat(room.hostId, room.hostName, room.hostAvatar,
              muted: widget.isHost && !_micOn),
          Text('${room.listenerCount} مستمع',
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 4,
              childAspectRatio: 0.8,
              children: [
                for (final s in _speakers)
                  _seat(s.userId, s.userName, s.avatar,
                      muted: s.isMuted, speaking: s.isSpeaking),
                for (var i = _speakers.length; i < 8; i++)
                  const Column(children: [
                    SizedBox(height: 8),
                    CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white10,
                        child: Icon(Icons.chair_alt, color: Colors.white38)),
                  ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: _hand ? Colors.white24 : Colors.white,
                      foregroundColor: _hand ? Colors.white : Colors.black,
                      minimumSize: const Size.fromHeight(48)),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() =>
                        widget.isHost ? _micOn = !_micOn : _hand = !_hand);
                  },
                  icon: Icon(widget.isHost
                      ? (_micOn ? Icons.mic : Icons.mic_off)
                      : Icons.back_hand_outlined),
                  label: Text(widget.isHost
                      ? (_micOn ? 'كتم المايك' : 'تشغيل المايك')
                      : (_hand ? 'إنزال اليد' : 'ارفع يدك')),
                ),
              ),
              const SizedBox(width: 12),
              if (widget.isHost)
                IconButton.filledTonal(
                  tooltip: 'قائمة انتظار المايك',
                icon: const Icon(Icons.queue_outlined),
                onPressed: () => showMicQueueSheet(
                  context,
                  seatedIds: _speakers.map((s) => s.userId).toSet(),
                  onAccept: (v) => setState(() => _speakers.add(
                        SpeakerModel(
                          userId: v.id,
                          userName: v.userName,
                          avatar: v.avatar,
                        ),
                      )),
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: Text(widget.isHost ? 'إنهاء الغرفة' : 'مغادرة'),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
