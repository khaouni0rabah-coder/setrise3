import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/comment_thread_controller.dart';
import '../data/in_memory_comment_repository.dart';
import '../domain/comment_repository.dart';
import '../domain/comment_target.dart';

/// Authenticated viewer data consumed by the comment composer.
///
/// Override this provider with the app's real signed-in user state. The
/// default is intentionally local-only and must never be used for production.
class CommentViewerIdentity {
  const CommentViewerIdentity({
    required this.id,
    required this.displayName,
    required this.username,
    this.avatarUrl,
  });

  final String id;
  final String displayName;
  final String username;
  final String? avatarUrl;
}

final commentViewerIdentityProvider = Provider<CommentViewerIdentity>(
  (ref) => const CommentViewerIdentity(
    id: 'local-viewer',
    displayName: 'You',
    username: '@you',
  ),
);

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => InMemoryCommentRepository(),
);

/// Each provider instance is isolated by `CommentTarget(type + id)`.
///
/// Override [commentViewerIdentityProvider] and [commentRepositoryProvider]
/// with the authenticated account and API-backed repository before shipping.
final commentThreadControllerProvider = ChangeNotifierProvider.autoDispose
    .family<CommentThreadController, CommentTarget>((ref, target) {
  final viewer = ref.watch(commentViewerIdentityProvider);
  final controller = CommentThreadController(
    repository: ref.watch(commentRepositoryProvider),
    target: target,
    currentUserId: viewer.id,
    currentUserName: viewer.displayName,
    currentUsername: viewer.username,
    currentUserAvatarUrl: viewer.avatarUrl,
  );
  controller.loadInitial();
  return controller;
});
