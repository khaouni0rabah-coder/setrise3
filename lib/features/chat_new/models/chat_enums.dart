/// Core domain enums for the SetRise Chat feature.

enum ConversationType {
  direct,
  group,
  channel;

  bool get isDirect => this == ConversationType.direct;
  bool get isGroup => this == ConversationType.group;
  bool get isChannel => this == ConversationType.channel;
}

enum MessageKind {
  text,
  image,
  video,
  videoNote,
  voice,
  file,
  poll,
  location,
  contact,
  sticker,
  system;

  bool get isMedia =>
      this == MessageKind.image ||
      this == MessageKind.video ||
      this == MessageKind.videoNote;

  bool get isRichCard =>
      this == MessageKind.poll ||
      this == MessageKind.location ||
      this == MessageKind.contact ||
      this == MessageKind.file;
}

enum MessageDeliveryStatus {
  sending,
  sent,
  delivered,
  read,
  failed;

  bool get isPending => this == MessageDeliveryStatus.sending;
  bool get isFailed => this == MessageDeliveryStatus.failed;
  bool get isConfirmed =>
      this == MessageDeliveryStatus.sent ||
      this == MessageDeliveryStatus.delivered ||
      this == MessageDeliveryStatus.read;
}

enum ChatFolderFilter {
  all,
  personal,
  groups,
  channels,
  unread,
}

enum MediaAssetType {
  image,
  video,
  videoNote,
  audio,
  document,
}

enum VoiceRecordingPhase {
  idle,
  recordingHold,
  recordingLocked,
  previewReady,
}

enum ChatCallDirection {
  incoming,
  outgoing,
  missed,
}

enum ChatCallMediaKind {
  voice,
  video,
}
