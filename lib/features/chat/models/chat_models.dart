// lib/features/chat/models/chat_models.dart
//
// Barrel file + aliases — يُصدّر نماذج chat من models.dart
// ويوفّر الأسماء التي تستخدمها بعض الملفات القديمة (ChatMessage, MessageType, MessageStatus, MessageReaction, ChatUser)
//
// هذا الملف يحل مشكلة وجود "نموذجين متضاربين" عبر توحيد كل المراجع إلى models.dart
//
// NOTE (merge fix): the typedefs below reference Message/MsgType/etc.,
// so `import` is required in addition to `export` — export alone does
// not bring names into this file's own scope.

import 'models.dart';

export 'models.dart';

// ─── Aliases للتوافق مع الكود القديم ─────────────────────────────────────

/// ChatMessage = Message (الاسم القديم)
typedef ChatMessage = Message;

/// MessageType = MsgType (الاسم القديم)
typedef MessageType = MsgType;

/// MessageStatus = MsgStatus (الاسم القديم)
typedef MessageStatus = MsgStatus;

/// MessageReaction = Reaction (الاسم القديم)
typedef MessageReaction = Reaction;

/// ChatUser = User (الاسم القديم)
typedef ChatUser = User;
