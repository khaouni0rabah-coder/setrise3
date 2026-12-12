import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/news/models/rize_post_model.dart';
import 'package:setrise/features/news/utils/rize_post_filters.dart';

void main() {
  final posts = <RizePostModel>[
    RizePostModel(
      id: '1', userId: 'u1', userName: 'A', username: '@a',
      text: 'Building with #flutter and #Dart',
    ),
    RizePostModel(
      id: '2', userId: 'u2', userName: 'B', username: '@b',
      text: 'SetRise design update #SetRise',
    ),
    RizePostModel(
      id: '3', userId: 'u3', userName: 'C', username: '@c',
      text: 'No hashtag in this post',
    ),
  ];

  test('returns all posts when no hashtag is selected', () {
    expect(filterRizePostsByHashtag(posts, null), hasLength(3));
    expect(filterRizePostsByHashtag(posts, '  '), hasLength(3));
  });

  test('matches hashtag without case sensitivity', () {
    final result = filterRizePostsByHashtag(posts, '#Flutter');
    expect(result, hasLength(1));
    expect(result.single.id, '1');
  });

  test('accepts hashtag values with or without the hash prefix', () {
    expect(filterRizePostsByHashtag(posts, 'setrise').single.id, '2');
  });

  test('does not match a shorter hashtag prefix inside a longer hashtag', () {
    final aiPost = RizePostModel(
      id: '4', userId: 'u4', userName: 'D', username: '@d',
      text: 'A post about #AIDev tooling',
    );
    expect(filterRizePostsByHashtag([aiPost], '#AI'), isEmpty);
  });

  test('returns an empty list when no post matches', () {
    expect(filterRizePostsByHashtag(posts, '#notfound'), isEmpty);
  });
}
