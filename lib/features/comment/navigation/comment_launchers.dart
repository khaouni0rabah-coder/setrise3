import 'package:flutter/material.dart';
import 'package:setrise/features/comment/domain/comment_item.dart';
import 'package:setrise/features/comment/domain/comment_target.dart';
import 'package:setrise/features/comment/models/comment_thread_node.dart';
import 'package:setrise/features/comment/screens/comment_thread_screen.dart';
import 'package:setrise/features/comment/widgets/comment_thread_view.dart';
import 'package:setrise/features/comment/widgets/comments_sheet.dart';

/// Typed entry points shared by feed cards, details and product pages.
/// The target type + ID must be supplied by each calling feature.
class CommentLaunchers {
  const CommentLaunchers._();

  static Future<void> openScreen(
    BuildContext context, {
    required CommentTarget target,
    String? contentOwnerId,
    bool Function(String userId)? isVerifiedUser,
    CommentThreadProfileCallback? onOpenProfile,
    ValueChanged<CommentItem>? onShareComment,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CommentThreadScreen(
          target: target,
          contentOwnerId: contentOwnerId,
          isVerifiedUser: isVerifiedUser,
          onOpenProfile: onOpenProfile,
          onShareComment: onShareComment,
        ),
      ),
    );
  }

  static Future<void> openSheet(
    BuildContext context, {
    required CommentTarget target,
    String? contentOwnerId,
    bool Function(String userId)? isVerifiedUser,
    CommentThreadProfileCallback? onOpenProfile,
    ValueChanged<CommentItem>? onShareComment,
  }) {
    return CommentsSheet.show(
      context,
      target: target,
      contentOwnerId: contentOwnerId,
      isVerifiedUser: isVerifiedUser,
      onOpenProfile: onOpenProfile,
      onShareComment: onShareComment,
    );
  }
}
