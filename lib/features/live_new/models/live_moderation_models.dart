import 'package:flutter/material.dart';
import 'live_models.dart';

enum ModActionKind {
  mute, unmute, kick, block, unblock, report, assignMod, revokeMod,
  removeSeat, seatMute, slowMode, blockedWords, pin, deleteMessage,
}
enum ReportStatus { open, resolved, dismissed }

class ModLogEntry {
  final int id;
  final ModActionKind kind;
  final String actorName, targetName;
  final String? reason;
  final int atMs;
  const ModLogEntry(this.id, this.kind, this.actorName, this.targetName, this.atMs, {this.reason});
}

class ModReport {
  final String id, reporterName, targetId, targetName, reason;
  final ReportStatus status;
  final int atMs;
  const ModReport({required this.id, required this.reporterName, required this.targetId,
      required this.targetName, required this.reason, required this.atMs,
      this.status = ReportStatus.open});
  ModReport withStatus(ReportStatus s) => ModReport(
      id: id, reporterName: reporterName, targetId: targetId, targetName: targetName,
      reason: reason, atMs: atMs, status: s);
}

/// مصفوفة صلاحيات مفروضة في المتحكم، لا في الواجهة فقط.
class LivePermissions {
  final bool endBroadcast, startPk, manageSeats, assignModerators, mute, kick,
      block, deleteMessages, slowMode, blockedWords, viewReports, hostSettings, pin, report;
  const LivePermissions({
    this.endBroadcast = false, this.startPk = false, this.manageSeats = false,
    this.assignModerators = false, this.mute = false, this.kick = false,
    this.block = false, this.deleteMessages = false, this.slowMode = false,
    this.blockedWords = false, this.viewReports = false, this.hostSettings = false,
    this.pin = false, this.report = true,
  });

  static const host = LivePermissions(
    endBroadcast: true, startPk: true, manageSeats: true, assignModerators: true,
    mute: true, kick: true, block: true, deleteMessages: true, slowMode: true,
    blockedWords: true, viewReports: true, hostSettings: true, pin: true,
  );
  static const moderator = LivePermissions(
    mute: true, kick: true, block: true, deleteMessages: true, slowMode: true,
    blockedWords: true, viewReports: true, pin: true,
  );
  static const viewer = LivePermissions();

  static LivePermissions forRole(LiveRole r) => switch (r) {
    LiveRole.host => host, LiveRole.moderator => moderator, LiveRole.viewer => viewer,
  };
}

String modActionLabel(ModActionKind k) => switch (k) {
  ModActionKind.mute => 'كتم', ModActionKind.unmute => 'إلغاء كتم',
  ModActionKind.kick => 'طرد', ModActionKind.block => 'حظر',
  ModActionKind.unblock => 'إلغاء حظر', ModActionKind.report => 'بلاغ',
  ModActionKind.assignMod => 'تعيين مشرف', ModActionKind.revokeMod => 'سحب إشراف',
  ModActionKind.removeSeat => 'إزالة من مقعد', ModActionKind.seatMute => 'كتم مقعد',
  ModActionKind.slowMode => 'وضع بطيء', ModActionKind.blockedWords => 'كلمات محظورة',
  ModActionKind.pin => 'تثبيت إعلان', ModActionKind.deleteMessage => 'حذف رسالة',
};

IconData modActionIcon(ModActionKind k) => switch (k) {
  ModActionKind.mute => Icons.mic_off, ModActionKind.unmute => Icons.mic,
  ModActionKind.kick => Icons.logout, ModActionKind.block => Icons.block,
  ModActionKind.unblock => Icons.lock_open, ModActionKind.report => Icons.flag,
  ModActionKind.assignMod => Icons.shield, ModActionKind.revokeMod => Icons.shield_outlined,
  ModActionKind.removeSeat => Icons.person_remove, ModActionKind.seatMute => Icons.volume_off,
  ModActionKind.slowMode => Icons.hourglass_bottom, ModActionKind.blockedWords => Icons.filter_alt,
  ModActionKind.pin => Icons.push_pin, ModActionKind.deleteMessage => Icons.delete_outline,
};

String roleLabel(LiveRole r) => switch (r) {
  LiveRole.host => 'صاحب البث', LiveRole.moderator => 'مشرف', LiveRole.viewer => 'مشاهد',
};
