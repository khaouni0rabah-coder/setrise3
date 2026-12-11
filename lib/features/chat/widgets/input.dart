import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_text_styles.dart';
import '../models/models.dart';

/// Aurora composer. The supplied controller, focus node and callbacks remain
/// the source of truth for message composition and sending.
class InputBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focus;
  final Function(String) onSend;
  final Function(MsgType) onMedia;

  const InputBar({
    super.key,
    required this.controller,
    required this.focus,
    required this.onSend,
    required this.onMedia,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 9, 8, 10),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.divider, width: 0.8),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            tooltip: 'Attach media',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.add_rounded, color: colors.textSecondary, size: 25),
            onPressed: () => _showMediaPicker(context),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              style: AuroraTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                hintText: 'رسالة...',
                hintStyle: AuroraTextStyles.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
                filled: true,
                fillColor: colors.surfaceVariant,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide(color: colors.divider, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide(color: colors.divider, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide(
                    color: Color.alphaBlend(
                      colors.secondary.withOpacity(AuroraColors.focusedRing),
                      colors.divider,
                    ),
                    width: 1.5,
                  ),
                ),
              ),
              onSubmitted: onSend,
            ),
          ),
          const SizedBox(width: 7),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final hasText = value.text.trim().isNotEmpty;
              return Semantics(
                button: true,
                label: 'إرسال رسالة',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => onSend(controller.text),
                    child: AnimatedContainer(
                      duration: MediaQuery.of(context).disableAnimations
                          ? Duration.zero
                          : AuroraMotion.micro,
                      curve: AuroraMotion.microCurve,
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: hasText
                            ? colors.brandViolet
                            : colors.surfaceVariant,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: hasText
                              ? colors.brandViolet
                              : colors.divider,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_upward_rounded,
                        size: 21,
                        color: hasText
                            ? colors.onBrandViolet
                            : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showMediaPicker(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      barrierColor: Colors.black.withOpacity(0.48),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (sheetContext) {
        final sheetColors = AuroraColors.ofContext(sheetContext);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 18, 12, 20),
            child: Row(
              children: [
                _mediaBtn(Icons.image_outlined, MsgType.image, sheetContext,
                    sheetColors, 'صورة'),
                _mediaBtn(Icons.videocam_outlined, MsgType.video, sheetContext,
                    sheetColors, 'فيديو'),
                _mediaBtn(Icons.mic_none_rounded, MsgType.audio, sheetContext,
                    sheetColors, 'صوت'),
                _mediaBtn(Icons.description_outlined, MsgType.file, sheetContext,
                    sheetColors, 'ملف'),
                _mediaBtn(Icons.location_on_outlined, MsgType.location,
                    sheetContext, sheetColors, 'موقع'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _mediaBtn(
    IconData icon,
    MsgType type,
    BuildContext sheetContext,
    AuroraColorTokens colors,
    String label,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.pop(sheetContext);
            onMedia(type);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: colors.secondary, size: 27),
                const SizedBox(height: 8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuroraTextStyles.caption.copyWith(
                    color: colors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
