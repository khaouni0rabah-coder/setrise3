import 'package:flutter/material.dart';
import 'chat_tokens.dart';

/// Selects the messaging ergonomics while preserving SetRise monochrome craft.
enum ChatLayoutStyle {
  /// Rich Telegram-inspired directional bubbles, folders, pinned banner, ticks.
  telegram,

  /// Sleek Instagram Direct-inspired minimal bubbles, notes rail, flat polish.
  instagramDirect,
}

/// Restrained monochrome chat background treatments (no loud gradients).
enum ChatWallpaperStyle {
  pureCanvas,
  graphiteMesh,
  architecturalGrid,
  editorialPaper,
}

/// Resolved theme bundle for the SetRise Chat feature.
@immutable
class ChatThemeData {
  const ChatThemeData({
    required this.palette,
    required this.layoutStyle,
    required this.wallpaperStyle,
  });

  final ChatPalette palette;
  final ChatLayoutStyle layoutStyle;
  final ChatWallpaperStyle wallpaperStyle;

  bool get isDark => palette.brightness == Brightness.dark;
  bool get isTelegramStyle => layoutStyle == ChatLayoutStyle.telegram;
  bool get isInstagramStyle => layoutStyle == ChatLayoutStyle.instagramDirect;

  static ChatThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ChatThemeScope>();
    if (scope != null) return scope.theme;
    final brightness =
        context.findAncestorWidgetOfExactType<Theme>()?.data.brightness ??
            Brightness.dark;
    return ChatThemeData(
      palette: brightness == Brightness.dark ? ChatPalette.dark : ChatPalette.light,
      layoutStyle: ChatLayoutStyle.telegram,
      wallpaperStyle: ChatWallpaperStyle.architecturalGrid,
    );
  }

  Color get incomingBubbleColor => palette.bubbleIncoming;
  Color get outgoingBubbleColor => palette.bubbleOutgoing;
  Color get incomingBubbleBorder => palette.bubbleIncomingBorder;
  Color get outgoingBubbleBorder => palette.bubbleOutgoingBorder;

  /// Resolves directional bubble corners tuned for Telegram vs Instagram Direct.
  BorderRadiusGeometry bubbleBorderRadius({required bool isMine}) {
    final r = isInstagramStyle ? ChatRadii.bubbleMinimal : ChatRadii.bubble;
    const tucked = 5.0;
    if (isTelegramStyle) {
      return BorderRadiusDirectional.only(
        topStart: Radius.circular(r),
        topEnd: Radius.circular(r),
        bottomStart: Radius.circular(isMine ? r : tucked),
        bottomEnd: Radius.circular(isMine ? tucked : r),
      );
    }
    return BorderRadius.circular(r);
  }

  /// Input pill radius tuned for the active messaging layout.
  double get composerInputRadius =>
      isInstagramStyle ? ChatRadii.bubbleMinimal : (ChatRadii.control + 8);

  ThemeData toMaterialTheme() {
    final p = palette;
    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: ColorScheme(
        brightness: p.brightness,
        primary: p.actionPrimary,
        onPrimary: p.onActionPrimary,
        secondary: p.textSecondary,
        onSecondary: p.canvas,
        error: p.statusError,
        onError: p.onActionPrimary,
        surface: p.surface,
        onSurface: p.textPrimary,
        surfaceContainerHighest: p.surfaceRaised,
        outline: p.outline,
      ),
      scaffoldBackgroundColor: p.canvas,
      canvasColor: p.canvas,
      dividerColor: p.outlineSubtle,
      splashColor: p.pressedOverlay,
      highlightColor: p.pressedOverlay,
      hoverColor: p.pressedOverlay,
      textTheme: TextTheme(
        headlineMedium: ChatTypography.displayTitle.copyWith(color: p.textPrimary),
        titleLarge: ChatTypography.screenTitle.copyWith(color: p.textPrimary),
        titleMedium: ChatTypography.sectionTitle.copyWith(color: p.textPrimary),
        bodyLarge: ChatTypography.body.copyWith(color: p.textPrimary),
        bodyMedium: ChatTypography.secondaryBody.copyWith(color: p.textSecondary),
        labelSmall: ChatTypography.metadata.copyWith(color: p.textTertiary),
        labelLarge: ChatTypography.button.copyWith(color: p.textPrimary),
      ),
      iconTheme: IconThemeData(color: p.textPrimary, size: ChatMetrics.iconSizeMd),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.surfaceOverlay,
        contentTextStyle: ChatTypography.secondaryBody.copyWith(color: p.textPrimary),
        actionTextColor: p.actionPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ChatRadii.control),
          side: BorderSide(color: p.outline),
        ),
      ),
    );
  }
}

/// Inherited scope exposing [ChatThemeData] to all chat widgets.
class ChatThemeScope extends InheritedWidget {
  const ChatThemeScope({super.key, required this.theme, required super.child});

  final ChatThemeData theme;

  @override
  bool updateShouldNotify(ChatThemeScope oldWidget) =>
      oldWidget.theme.palette != theme.palette ||
      oldWidget.theme.layoutStyle != theme.layoutStyle ||
      oldWidget.theme.wallpaperStyle != theme.wallpaperStyle;
}

/// Custom painter rendering crisp, pixel-snapped monochrome chat wallpapers
/// without expensive blur filters or per-frame allocations.
class ChatWallpaperPainter extends CustomPainter {
  const ChatWallpaperPainter({required this.palette, required this.style});

  final ChatPalette palette;
  final ChatWallpaperStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = palette.canvas);

    switch (style) {
      case ChatWallpaperStyle.pureCanvas:
        return;
      case ChatWallpaperStyle.graphiteMesh:
        final topGlow = Paint()
          ..shader = RadialGradient(
            center: const Alignment(0.0, -0.55),
            radius: 1.15,
            colors: <Color>[
              palette.surfaceSubtle.alphaFactor(isDark ? 0.85 : 0.9),
              palette.canvas,
            ],
          ).createShader(bounds);
        canvas.drawRect(bounds, topGlow);
        return;
      case ChatWallpaperStyle.architecturalGrid:
        final dotPaint = Paint()
          ..color = palette.outline.alphaFactor(isDark ? 0.34 : 0.55);
        const step = 26.0;
        for (double y = step * 0.5; y < size.height; y += step) {
          for (double x = step * 0.5; x < size.width; x += step) {
            canvas.drawCircle(Offset(x, y), 0.9, dotPaint);
          }
        }
        return;
      case ChatWallpaperStyle.editorialPaper:
        final linePaint = Paint()
          ..color = palette.outlineSubtle.alphaFactor(isDark ? 0.55 : 0.85)
          ..strokeWidth = 1.0;
        const lineStep = 34.0;
        for (double y = lineStep; y < size.height; y += lineStep) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
        }
        return;
    }
  }

  bool get isDark => palette.brightness == Brightness.dark;

  @override
  bool shouldRepaint(ChatWallpaperPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.style != style;
}
