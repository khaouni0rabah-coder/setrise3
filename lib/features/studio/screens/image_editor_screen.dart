library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pro_image_editor/pro_image_editor.dart';

import '../theme/studio_colors.dart';

class ImageEditorScreen extends ConsumerStatefulWidget {
  const ImageEditorScreen({
    super.key,
    required this.imageBytes,
    this.onSave,
  });

  final Uint8List imageBytes;
  final ValueChanged<Uint8List>? onSave;

  @override
  ConsumerState<ImageEditorScreen> createState() =>
      _ImageEditorScreenState();
}

class _ImageEditorScreenState extends ConsumerState<ImageEditorScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StudioColors.canvas,
      body: SafeArea(
        child: ProImageEditor.memory(
          widget.imageBytes,
          callbacks: ProImageEditorCallbacks(
            onImageEditingComplete: (bytes) async {
              widget.onSave?.call(bytes);
              if (mounted) Navigator.of(context).pop(bytes);
            },
          ),
          configs: ProImageEditorConfigs(
            theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: StudioColors.canvas),
            cropRotateEditor: const CropRotateEditorConfigs(
              enabled: true,
              showFlipButton: true,
              showRotateButton: true,
              aspectRatios: [
                AspectRatioItem(text: 'Free', value: null),
                AspectRatioItem(text: '9:16', value: 9 / 16),
                AspectRatioItem(text: '4:5', value: 4 / 5),
                AspectRatioItem(text: '1:1', value: 1.0),
                AspectRatioItem(text: '4:3', value: 4 / 3),
                AspectRatioItem(text: '16:9', value: 16 / 9),
              ],
            ),
            filterEditor: FilterEditorConfigs(
              enabled: true,
              filterList: presetFiltersList,
            ),
            stickerEditor: StickerEditorConfigs(
              enabled: true,
              initWidth: 100,
              builder: (setLayer, scrollController) => _buildStickerSheet(context, setLayer, scrollController),
            ),
            textEditor:
                const TextEditorConfigs(enabled: true, initFontSize: 32),
            paintEditor:
                const PaintEditorConfigs(enabled: true, enableModeFreeStyle: true),
          ),
        ),
      ),
    );
  }

  Widget _buildStickerSheet(BuildContext context, Function(WidgetLayer) setLayer, ScrollController scrollController) {
    final emojis = [
      '😀', '😂', '😍', '🥰', '😎', '🤩', '🔥', '💯',
      '👍', '👏', '🙌', '🎉', '❤️', '💔', '✨', '⭐'
    ];
    return Container(
      color: StudioColors.surface,
      height: 240,
      child: GridView.builder(
        padding: const EdgeInsets.all(StudioSpacing.md),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
          mainAxisSpacing: StudioSpacing.sm,
          crossAxisSpacing: StudioSpacing.sm,
        ),
        itemCount: emojis.length,
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => setLayer(WidgetLayer(widget: Text(emojis[i], style: const TextStyle(fontSize: 32)))),
          child: Center(
            child: Text(emojis[i], style: const TextStyle(fontSize: 28)),
          ),
        ),
      ),
    );
  }
}
