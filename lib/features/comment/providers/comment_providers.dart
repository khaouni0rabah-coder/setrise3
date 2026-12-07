import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/comment_thread_controller.dart';
import '../data/in_memory_comment_repository.dart';
import '../domain/comment_repository.dart';
import '../domain/comment_target.dart';

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => InMemoryCommentRepository(),
);

/// Each provider instance is isolated by `CommentTarget(type + id)`.
///
/// Replace the demo viewer identity with the authenticated user provider
/// before connecting this controller to production APIs.
final commentThreadControllerProvider = ChangeNotifierProvider.autoDispose
    .family<CommentThreadController, CommentTarget>((ref, target) {
  final controller = CommentThreadController(
    repository: ref.watch(commentRepositoryProvider),
    target: target,
    currentUserId: 'local-viewer',
    currentUserName: 'You',
    currentUsername: '@you',
  );
  controller.loadInitial();
  return controller;
});
