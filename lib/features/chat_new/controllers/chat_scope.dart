import 'package:flutter/material.dart';

import 'chat_controller.dart';

/// Inherited scope providing [ChatController] down the widget tree without
/// introducing external state-management packages.
class ChatScope extends InheritedNotifier<ChatController> {
  const ChatScope({
    super.key,
    required ChatController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Subscribes the calling widget to [ChatController] updates.
  static ChatController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ChatScope>();
    assert(scope != null, 'ChatScope not found in widget tree.');
    return scope!.notifier!;
  }

  /// Reads [ChatController] once without subscribing to rebuilds.
  static ChatController read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<ChatScope>();
    final scope = element?.widget as ChatScope?;
    assert(scope != null, 'ChatScope not found in widget tree.');
    return scope!.notifier!;
  }
}
