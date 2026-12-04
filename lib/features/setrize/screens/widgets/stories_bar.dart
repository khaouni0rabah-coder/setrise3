// Shared Aurora story rail used by the SetRise feed.
import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';
import 'package:setrise/features/setrize/models/story_model.dart';

class SetrizeStoriesBar extends StatelessWidget {
  final List<StoryModel> stories;
  final ValueChanged<StoryModel> onStoryTap;

  const SetrizeStoriesBar({
    super.key,
    required this.stories,
    required this.onStoryTap,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 158,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: stories.length,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) {
        final story = stories[i];
        final isOwn = story.status == StoryStatus.own;
        return AuroraStoryCard(
          imageUrl: story.avatar,
          name: story.username.replaceFirst('@', ''),
          isViewed: story.status == StoryStatus.seen,
          isLive: story.isLive,
          isOwn: isOwn,
          placeholder: story.avatar == null && !isOwn
              ? ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Center(
                    child: Text(
                      story.username.isEmpty
                          ? '?'
                          : story.username[0].toUpperCase(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                )
              : null,
          onTap: () {
            AuroraHaptics.selection();
            onStoryTap(story);
          },
        );
      },
    ),
  );
}
