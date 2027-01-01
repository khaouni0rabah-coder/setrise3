import 'package:flutter/material.dart';

import '../controllers/chat_composer_controller.dart';
import '../models/chat_enums.dart';
import '../models/chat_media.dart';
import '../services/chat_media_service.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import 'chat_interactive_controls.dart';
import 'chat_media_widgets.dart';

/// Telegram + Instagram Direct hybrid composer bar with isolated local state.
///
/// Supports:
/// - Animated reply / edit context banner,
/// - Staged multi-attachment tray (photos, videos, files) prior to sending,
/// - Live voice recording with animated waveform, hands-free lock, and cancel,
/// - Morphing Mic / Send button inside a fixed 44×44 circular footprint.
class ChatComposerBar extends StatefulWidget {
  const ChatComposerBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onSaveDraft,
    required this.onOpenAttachmentSheet,
    required this.onOpenStickerEmojiSheet,
    required this.onQuickPhotoCapture,
    this.isChannelBroadcast = false,
    this.hintText = 'اكتب رسالة...',
  });

  final ChatComposerController controller;
  final VoidCallback onSend;
  final ValueChanged<String> onSaveDraft;
  final VoidCallback onOpenAttachmentSheet;
  final VoidCallback onOpenStickerEmojiSheet;
  final VoidCallback onQuickPhotoCapture;
  final bool isChannelBroadcast;
  final String hintText;

  @override
  State<ChatComposerBar> createState() => _ChatComposerBarState();
}

class _ChatComposerBarState extends State<ChatComposerBar> {
  late final TextEditingController _textController;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.controller.text);
    _focusNode = FocusNode();
    widget.controller.addListener(_syncExternalChanges);
  }

  @override
  void didUpdateWidget(ChatComposerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncExternalChanges);
      widget.controller.addListener(_syncExternalChanges);
      _textController.text = widget.controller.text;
    }
  }

  void _syncExternalChanges() {
    if (!mounted) return;
    final ctrlText = widget.controller.text;
    if (_textController.text != ctrlText) {
      _textController.value = TextEditingValue(
        text: ctrlText,
        selection: TextSelection.collapsed(offset: ctrlText.length),
      );
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncExternalChanges);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleTextChanged(String value) {
    widget.controller.updateText(value);
    widget.onSaveDraft(value);
  }

  void _handleSubmit() {
    if (!widget.controller.canSend) return;
    _focusNode.unfocus();
    widget.onSend();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final composer = widget.controller;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.outlineSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Reply or Edit context banner.
            AnimatedSize(
              duration: reduced ? Duration.zero : ChatMotion.fast,
              curve: ChatMotion.standardCurve,
              child: composer.replyTarget != null
                  ? _ContextStrip(
                      icon: Icons.reply_rounded,
                      title: 'رد على ${composer.replyTarget!.senderName}',
                      subtitle: composer.replyTarget!.snippet,
                      onCancel: composer.clearContext,
                    )
                  : composer.editingMessage != null
                      ? _ContextStrip(
                          icon: Icons.edit_outlined,
                          title: 'تعديل الرسالة',
                          subtitle: composer.editingMessage!.text,
                          onCancel: composer.clearContext,
                        )
                      : const SizedBox.shrink(),
            ),
            // Staged attachments preview tray.
            AnimatedSize(
              duration: reduced ? Duration.zero : ChatMotion.fast,
              curve: ChatMotion.standardCurve,
              child: composer.hasStagedAttachments
                  ? _StagedAttachmentsTray(
                      attachments: composer.stagedAttachments,
                      onRemove: composer.removeStagedAttachment,
                      onClearAll: composer.clearStagedAttachments,
                    )
                  : const SizedBox.shrink(),
            ),
            if (composer.isRecording)
              _VoiceRecordingBar(
                controller: composer,
                onSendRecordedVoice: () {
                  final audio = composer.stopVoiceRecording();
                  if (audio != null) {
                    composer.stageAttachment(audio);
                    widget.onSend();
                  }
                },
              )
            else
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: ChatSpacing.xs,
                  end: ChatSpacing.xs,
                  top: ChatSpacing.xs,
                  bottom: ChatSpacing.xs,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    ChatIconButton(
                      icon: Icons.sentiment_satisfied_alt_rounded,
                      tooltip: 'ملصقات ورموز',
                      iconColor: palette.textSecondary,
                      onPressed: () {
                        ChatHaptics.selection();
                        _focusNode.unfocus();
                        widget.onOpenStickerEmojiSheet();
                      },
                    ),
                    Expanded(
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: 44,
                          maxHeight: 132,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surfaceSubtle,
                          borderRadius: BorderRadius.circular(ChatRadii.control + 8),
                          border: Border.all(color: palette.outline),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _textController,
                                focusNode: _focusNode,
                                minLines: 1,
                                maxLines: 5,
                                textInputAction: TextInputAction.newline,
                                keyboardType: TextInputType.multiline,
                                onChanged: _handleTextChanged,
                                style: ChatTypography.body.copyWith(
                                  color: palette.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  hintText: composer.hasStagedAttachments
                                      ? 'أضف وصفاً للمرفقات...'
                                      : (widget.isChannelBroadcast
                                          ? 'اكتب منشوراً للقناة...'
                                          : widget.hintText),
                                  hintStyle: ChatTypography.body.copyWith(
                                    color: palette.textTertiary,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: ChatSpacing.sm,
                                    vertical: 11,
                                  ),
                                ),
                              ),
                            ),
                            ChatIconButton(
                              icon: Icons.attach_file_rounded,
                              tooltip: 'إرفاق صور أو فيديو أو ملف أو استطلاع',
                              iconColor: palette.textSecondary,
                              size: 42,
                              iconSize: 21,
                              onPressed: () {
                                ChatHaptics.selection();
                                _focusNode.unfocus();
                                widget.onOpenAttachmentSheet();
                              },
                            ),
                            if (composer.text.trim().isEmpty &&
                                !composer.hasStagedAttachments)
                              ChatIconButton(
                                icon: Icons.photo_camera_outlined,
                                tooltip: 'التقاط وإرسال صورة سريعة',
                                iconColor: palette.textSecondary,
                                size: 42,
                                iconSize: 21,
                                onPressed: () {
                                  ChatHaptics.light();
                                  _focusNode.unfocus();
                                  widget.onQuickPhotoCapture();
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SendMicMorphButton(
                      canSend: composer.canSend,
                      isRecording: composer.isRecording,
                      isSubmitting: composer.isSubmitting,
                      onSend: _handleSubmit,
                      onStartRecord: () {
                        _focusNode.unfocus();
                        composer.startVoiceRecording(handsFree: true);
                      },
                      onStopRecord: () {
                        final audio = composer.stopVoiceRecording();
                        if (audio != null) {
                          composer.stageAttachment(audio);
                          widget.onSend();
                        }
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ContextStrip extends StatelessWidget {
  const _ContextStrip({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onCancel,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Container(
      padding: const EdgeInsetsDirectional.only(
        start: ChatSpacing.md,
        end: ChatSpacing.xs,
        top: ChatSpacing.xs,
        bottom: ChatSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceSubtle,
        border: Border(bottom: BorderSide(color: palette.outlineSubtle)),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: palette.textSecondary),
          const SizedBox(width: ChatSpacing.xs),
          Container(
            width: 3,
            height: 30,
            decoration: BoxDecoration(
              color: palette.actionPrimary,
              borderRadius: BorderRadius.circular(ChatRadii.pill),
            ),
          ),
          const SizedBox(width: ChatSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ChatTypography.metadata.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ChatTypography.metadata.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ChatIconButton(
            icon: Icons.close_rounded,
            tooltip: 'إلغاء',
            size: 40,
            iconSize: 18,
            iconColor: palette.textSecondary,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _StagedAttachmentsTray extends StatelessWidget {
  const _StagedAttachmentsTray({
    required this.attachments,
    required this.onRemove,
    required this.onClearAll,
  });

  final List<ChatDraftAttachment> attachments;
  final ValueChanged<String> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(
        horizontal: ChatSpacing.sm,
        vertical: ChatSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceSubtle,
        border: Border(bottom: BorderSide(color: palette.outlineSubtle)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: attachments.length,
              separatorBuilder: (_, __) => const SizedBox(width: ChatSpacing.xs),
              itemBuilder: (BuildContext context, int index) {
                final item = attachments[index];
                return Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        color: palette.surfaceRaised,
                        borderRadius: BorderRadius.circular(ChatRadii.control),
                        border: Border.all(color: palette.outline),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: item.type == MediaAssetType.document
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(
                                  Icons.description_outlined,
                                  size: 24,
                                  color: palette.textPrimary,
                                ),
                                const SizedBox(height: 4),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    item.fileName ?? 'ملف',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: ChatTypography.counter.copyWith(
                                      color: palette.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : item.type == MediaAssetType.audio
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Icon(
                                        Icons.mic_rounded,
                                        size: 22,
                                        color: palette.textPrimary,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        ChatMediaService.formatDuration(item.duration),
                                        style: ChatTypography.counter.copyWith(
                                          color: palette.textSecondary,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Stack(
                                  fit: StackFit.expand,
                                  children: <Widget>[
                                    ChatMediaVisual(
                                      attachment: item.toMediaAttachment(),
                                      fit: BoxFit.cover,
                                      showDurationBadge:
                                          item.type == MediaAssetType.video,
                                    ),
                                    if (item.type == MediaAssetType.videoNote)
                                      Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.alphaFactor(0.6),
                                            borderRadius: BorderRadius.circular(
                                              ChatRadii.pill,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.videocam_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                    ),
                    PositionedDirectional(
                      top: 2,
                      end: 2,
                      child: GestureDetector(
                        onTap: () {
                          ChatHaptics.selection();
                          onRemove(item.id);
                        },
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: Colors.black.alphaFactor(0.75),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.close_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: ChatSpacing.xs),
          TextButton(
            onPressed: () {
              ChatHaptics.selection();
              onClearAll();
            },
            child: Text(
              'مسح',
              style: ChatTypography.metadata.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceRecordingBar extends StatelessWidget {
  const _VoiceRecordingBar({
    required this.controller,
    required this.onSendRecordedVoice,
  });

  final ChatComposerController controller;
  final VoidCallback onSendRecordedVoice;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);
    final isLocked = controller.recordingPhase == VoiceRecordingPhase.recordingLocked;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ChatSpacing.sm,
        vertical: ChatSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          ChatIconButton(
            icon: Icons.delete_outline_rounded,
            tooltip: 'إلغاء التسجيل الصوتي',
            iconColor: palette.statusError,
            onPressed: () {
              ChatHaptics.light();
              controller.cancelVoiceRecording();
            },
          ),
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: ChatSpacing.sm),
              decoration: BoxDecoration(
                color: palette.surfaceSubtle,
                borderRadius: BorderRadius.circular(ChatRadii.pill),
                border: Border.all(color: palette.outline),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: palette.statusLive.alphaFactor(
                        reduced ? 1.0 : 0.85,
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: ChatSpacing.xs),
                  Text(
                    ChatMediaService.formatDuration(controller.recordingDuration),
                    style: ChatTypography.counter.copyWith(
                      color: palette.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: ChatSpacing.sm),
                  Expanded(
                    child: CustomPaint(
                      painter: _LiveRecordingWaveformPainter(
                        samples: controller.liveWaveform,
                        color: palette.textPrimary,
                      ),
                      child: const SizedBox(height: 24),
                    ),
                  ),
                  if (!isLocked) ...<Widget>[
                    const SizedBox(width: ChatSpacing.xs),
                    Text(
                      'قفل',
                      style: ChatTypography.metadata.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (!isLocked)
            ChatIconButton(
              icon: Icons.lock_outline_rounded,
              tooltip: 'تسجيل بدون استمرار الضغط',
              backgroundColor: palette.surfaceSubtle,
              onPressed: () {
                ChatHaptics.selection();
                controller.lockVoiceRecording();
              },
            )
          else
            SendMicMorphButton(
              canSend: false,
              isRecording: true,
              isSubmitting: controller.isSubmitting,
              onSend: onSendRecordedVoice,
              onStartRecord: () {},
              onStopRecord: onSendRecordedVoice,
            ),
        ],
      ),
    );
  }
}

class _LiveRecordingWaveformPainter extends CustomPainter {
  const _LiveRecordingWaveformPainter({
    required this.samples,
    required this.color,
  });

  final List<double> samples;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) return;
    const barWidth = 2.6;
    const gap = 3.0;
    final maxBars = (size.width / (barWidth + gap)).floor().clamp(1, samples.length);
    final visible = samples.sublist(samples.length - maxBars);
    final paint = Paint()..color = color.alphaFactor(0.85);

    for (var i = 0; i < visible.length; i++) {
      final h = (size.height * visible[i].clamp(0.16, 0.96)).clamp(4.0, size.height);
      final left = i * (barWidth + gap);
      final top = (size.height - h) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, top, barWidth, h),
          const Radius.circular(1.3),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LiveRecordingWaveformPainter oldDelegate) {
    return oldDelegate.samples.length != samples.length ||
        oldDelegate.color != color;
  }
}
