import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/models.dart';

/// Aurora chat message presentation.
/// Keeps the existing message model and callbacks intact.
class MessageBubble extends StatelessWidget {
  final Message message;
  final Function(Message) onLongPress;
  final Function(Message, String) onReact;

  const MessageBubble({
    super.key,
    required this.message,
    required this.onLongPress,
    required this.onReact,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final isMe = message.isMe;
    final isText = message.type == MsgType.text;
    final ownBubbleColor = Color.alphaBlend(
      colors.primary.withOpacity(0.10),
      colors.surfaceVariant,
    );

    final content = Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.isDeleted)
          _DeletedMessage(colors: colors)
        else if (isText)
          Text(
            message.text ?? '',
            style: AuroraTextStyles.bodyMedium.copyWith(
              color: colors.textPrimary,
              fontSize: 15,
              height: 1.45,
            ),
          )
        else
          _MediaMessage(message: message, colors: colors),
        if (isMe && message.status == MsgStatus.read)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              'Seen',
              style: AuroraTextStyles.caption.copyWith(
                color: colors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
      ],
    );

    final decoratedContent = isMe
        ? AnimatedContainer(
            duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
            curve: AuroraMotion.standardCurve,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: ownBubbleColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4),
              ),
              border: Border.all(
                color: colors.divider.withOpacity(0.45),
                width: 0.7,
              ),
            ),
            child: content,
          )
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: content,
          );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: reduceMotion ? 1 : 0, end: 1),
      duration: reduceMotion ? Duration.zero : AuroraMotion.passiveMount,
      curve: AuroraMotion.passiveMountCurve,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, AuroraMotion.passiveMountTranslateY * (1 - value)),
          child: child,
        ),
      ),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            child: GestureDetector(
              onLongPress: () => onLongPress(message),
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  decoratedContent,
                  if (message.reactions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: message.reactions.map((reaction) {
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => onReact(message, reaction.emoji),
                              child: AnimatedContainer(
                                duration: reduceMotion
                                    ? Duration.zero
                                    : AuroraMotion.micro,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: reaction.mine
                                      ? colors.brandViolet.withOpacity(0.16)
                                      : colors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: reaction.mine
                                        ? colors.brandViolet.withOpacity(0.55)
                                        : colors.divider,
                                  ),
                                ),
                                child: Text(
                                  '${reaction.emoji} ${reaction.count}',
                                  style: AuroraTextStyles.caption.copyWith(
                                    color: colors.textPrimary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeletedMessage extends StatelessWidget {
  final AuroraColorTokens colors;
  const _DeletedMessage({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.remove_circle_outline, size: 14, color: colors.textSecondary),
        const SizedBox(width: 6),
        Text(
          'تم حذف هذه الرسالة',
          style: AuroraTextStyles.bodyMedium.copyWith(
            color: colors.textSecondary,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}

class _MediaMessage extends StatelessWidget {
  final Message message;
  final AuroraColorTokens colors;
  const _MediaMessage({required this.message, required this.colors});

  @override
  Widget build(BuildContext context) {
    final details = <String>[];
    if (message.fileName != null && message.fileName!.trim().isNotEmpty) {
      details.add(message.fileName!);
    }
    if (message.fileSizeText.isNotEmpty) details.add(message.fileSizeText);
    if (message.locationName != null && message.locationName!.trim().isNotEmpty) {
      details.add(message.locationName!);
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message.mediaEmoji ?? _mediaFallback(message.type),
            style: const TextStyle(fontSize: 30)),
        if (details.isNotEmpty) ...[
          const SizedBox(width: 9),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: details
                  .map(
                    (detail) => Text(
                      detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }

  String _mediaFallback(MsgType type) {
    switch (type) {
      case MsgType.image:
        return '🖼️';
      case MsgType.video:
        return '🎥';
      case MsgType.audio:
        return '🎵';
      case MsgType.file:
        return '📄';
      case MsgType.location:
        return '📍';
      case MsgType.sticker:
        return '😊';
      case MsgType.poll:
        return '📊';
      case MsgType.text:
        return '📎';
    }
  }
}
