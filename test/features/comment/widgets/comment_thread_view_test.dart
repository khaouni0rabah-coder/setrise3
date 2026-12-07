import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/comment/models/comment_thread_node.dart';
import 'package:setrise/features/comment/widgets/comment_thread_view.dart';

void main() {
  final thread = <CommentThreadNode>[
    CommentThreadNode(
      id: 'root-1',
      author: const CommentThreadAuthor(
        id: 'user-1',
        displayName: 'Rabah Khaouni',
        username: '@rabah8winner',
        isVerified: true,
        isContentOwner: true,
      ),
      text: 'This is the original comment.',
      createdAt: DateTime(2026, 12, 8, 10),
      replyCount: 1,
      replies: [
        CommentThreadNode(
          id: 'reply-1',
          author: const CommentThreadAuthor(
            id: 'user-2',
            displayName: 'Sara',
            username: 'sara_creator',
          ),
          text: 'This is a reply connected to the parent.',
          createdAt: DateTime(2026, 12, 8, 10, 5),
          replyToUsername: '@rabah8winner',
          replyCount: 1,
          replies: [
            CommentThreadNode(
              id: 'reply-1-1',
              author: const CommentThreadAuthor(
                id: 'user-3',
                displayName: 'Omar',
                username: 'omar_live',
              ),
              text: 'A nested reply, connected at the next level.',
              createdAt: DateTime(2026, 12, 8, 10, 7),
              replyToUsername: 'sara_creator',
            ),
          ],
        ),
      ],
    ),
  ];

  testWidgets('shows display name, @handle and verified author markers',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CommentThreadView(comments: thread),
          ),
        ),
      ),
    );

    expect(find.text('Rabah Khaouni'), findsOneWidget);
    expect(find.text('@rabah8winner'), findsOneWidget);
    expect(find.text('Author'), findsOneWidget);
    expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
  });

  testWidgets('renders nested replies and reply context', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CommentThreadView(comments: thread),
          ),
        ),
      ),
    );

    expect(find.text('This is a reply connected to the parent.'), findsOneWidget);
    expect(find.text('A nested reply, connected at the next level.'), findsOneWidget);
    expect(find.text('Replying to @rabah8winner'), findsOneWidget);
    expect(find.text('Replying to @sara_creator'), findsOneWidget);
  });
}
