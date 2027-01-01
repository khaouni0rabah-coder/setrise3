import 'package:flutter/material.dart';

enum LiveMode { camera, audio, multiGuest, game, virtual }
enum LiveRole { host, moderator, viewer }
enum SeatStatus { empty, occupied, muted }
enum LiveConnection { idle, initializing, connecting, connected, degraded, reconnecting, disconnected, ended, permissionDenied }
enum PermissionState { unknown, granted, denied }
enum ChatKind { message, join, gift, system, mod }
enum ChatStatus { sending, sent, failed, blocked }
enum ChatSendResult { sent, mutedOrBlocked, blockedWord, rateLimited }
enum GiftSendStatus { pending, acknowledged, failed }
enum PkMode { oneVOne, team, multi }

class LiveUser {
  final String id, name; final int hue;
  const LiveUser(this.id, this.name, this.hue);
}
class LiveSeat {
  final int index; final LiveUser? user; final SeatStatus status;
  const LiveSeat(this.index, {this.user, this.status = SeatStatus.empty});
  LiveSeat copy({LiveUser? user, SeatStatus? status}) =>
      LiveSeat(index, user: user ?? this.user, status: status ?? this.status);
}
class Gift {
  final String id, name; final IconData icon; final int cost, tier;
  const Gift(this.id, this.name, this.icon, this.cost, this.tier);
}
class ChatEvent {
  final int id; final ChatKind kind; final String userId, name, text;
  final String? giftId; final ChatStatus status;
  const ChatEvent(this.id, this.kind, this.userId, this.name, this.text,
      {this.giftId, this.status = ChatStatus.sent});
  ChatEvent withStatus(ChatStatus s) =>
      ChatEvent(id, kind, userId, name, text, giftId: giftId, status: s);
}
class GiftSend {
  final int id; final Gift gift; final GiftSendStatus status; final int attempts;
  const GiftSend(this.id, this.gift, this.status, {this.attempts = 1});
  GiftSend copy({GiftSendStatus? status, int? attempts}) =>
      GiftSend(id, gift, status ?? this.status, attempts: attempts ?? this.attempts);
}
class WaitingRequest { final LiveUser user; const WaitingRequest(this.user); }
class PkState {
  final bool active; final PkMode mode; final LiveUser? opponent;
  final int totalSec, remainSec, myScore, opScore;
  const PkState({this.active = false, this.mode = PkMode.oneVOne, this.opponent,
      this.totalSec = 300, this.remainSec = 300, this.myScore = 0, this.opScore = 0});
  PkState copy({bool? active, PkMode? mode, LiveUser? opponent, int? totalSec,
      int? remainSec, int? myScore, int? opScore}) => PkState(
      active: active ?? this.active, mode: mode ?? this.mode, opponent: opponent ?? this.opponent,
      totalSec: totalSec ?? this.totalSec, remainSec: remainSec ?? this.remainSec,
      myScore: myScore ?? this.myScore, opScore: opScore ?? this.opScore);
}
class LiveSettings {
  final bool mirror, flip, fillLight, slowMode, showEmptySeats, autoPk, recommend;
  const LiveSettings({this.mirror = false, this.flip = false, this.fillLight = false,
      this.slowMode = false, this.showEmptySeats = true, this.autoPk = false, this.recommend = true});
  LiveSettings copy({bool? mirror, bool? flip, bool? fillLight, bool? slowMode,
      bool? showEmptySeats, bool? autoPk, bool? recommend}) => LiveSettings(
      mirror: mirror ?? this.mirror, flip: flip ?? this.flip, fillLight: fillLight ?? this.fillLight,
      slowMode: slowMode ?? this.slowMode, showEmptySeats: showEmptySeats ?? this.showEmptySeats,
      autoPk: autoPk ?? this.autoPk, recommend: recommend ?? this.recommend);
}
const kLayouts = <String>['شاشة كاملة','لوحة مرنة تلقائيا','شبكة مرنة تلقائيا','شبكة ثابتة','لوحة ثابتة','جنبًا إلى جنب','تسليط الضوء','صفان على جانبي الشاشة |','صفان على جانبي الشاشة ‖'];
const kCategories = ['دردشة','المواعدة','الألعاب','الاهتمامات','عاطفية'];
const kModesLabels = {LiveMode.camera:'بث مباشر',LiveMode.audio:'بث صوتي',LiveMode.multiGuest:'بث متعدد الضيوف',LiveMode.game:'العاب البث',LiveMode.virtual:'البث الافتراضي'};
