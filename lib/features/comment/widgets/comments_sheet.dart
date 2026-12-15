import 'package:flutter/material.dart';
import 'package:setrise/features/comment/domain/comment_item.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';
import 'package:setrise/features/comment/models/comment_thread_node.dart';
import 'package:setrise/features/comment/screens/comment_thread_screen.dart';
import 'package:setrise/features/comment/widgets/comment_thread_view.dart';

/// Opens the Phase A discussion screen as a rounded bottom sheet.
class CommentsSheet {
  const CommentsSheet._();

  static Future<void> show(
    BuildContext context, {
    required CommentTarget target,
    String? contentOwnerId,
    bool Function(String userId)? isVerifiedUser,
    CommentThreadProfileCallback? onOpenProfile,
    ValueChanged<CommentItem>? onShareComment,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.92,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: CommentThreadScreen(
            target: target,
            contentOwnerId: contentOwnerId,
            isVerifiedUser: isVerifiedUser,
            onOpenProfile: onOpenProfile,
            onShareComment: onShareComment,
          ),
        ),
      ),
    );
  }
}
