enum LiveAccessMode { public, ticket, invite }
enum PrivateRoomKind { video, audio }
enum AccessRequestStatus { pending, approved, denied, cancelled }
enum GrantSource { ticket, invite, approval }

/// حالات الشراء الصادقة. unknown ليست فشلاً ولا نجاحاً.
enum TicketPurchaseStatus {
  idle, creating, awaitingConfirmation, confirming,
  confirmed, failed, unknown, unavailable,
}

class LiveContact {
  final String id, name, handle;
  const LiveContact(this.id, this.name, this.handle);
}

class PrivateRoom {
  final String id, title, hostId, hostName;
  final PrivateRoomKind kind;
  final LiveAccessMode mode;
  final int price, capacity, seedGranted;
  final bool meInvited;
  const PrivateRoom({
    required this.id, required this.title, required this.hostId,
    required this.hostName, required this.kind, required this.mode,
    this.price = 0, this.capacity = 50, this.seedGranted = 0,
    this.meInvited = false,
  });
}

class AccessRequest {
  final String id;
  final LiveContact user;
  final AccessRequestStatus status;
  const AccessRequest(this.id, this.user, {this.status = AccessRequestStatus.pending});
  AccessRequest withStatus(AccessRequestStatus s) => AccessRequest(id, user, status: s);
}

class AccessGrant {
  final String userId, name;
  final GrantSource source;
  final int paid, atMs;
  const AccessGrant(this.userId, this.name, this.source, this.atMs, {this.paid = 0});
}

class TicketPurchase {
  final String id, roomId;
  final int amount;
  final TicketPurchaseStatus status;
  final String? message;
  const TicketPurchase(this.id, this.roomId, this.amount, this.status, {this.message});
  TicketPurchase copy({TicketPurchaseStatus? status, String? message}) =>
      TicketPurchase(id, roomId, amount, status ?? this.status, message: message ?? this.message);
}

String accessModeLabel(LiveAccessMode m) => switch (m) {
  LiveAccessMode.public => 'عام',
  LiveAccessMode.ticket => 'بتذكرة',
  LiveAccessMode.invite => 'دعوة فقط',
};
