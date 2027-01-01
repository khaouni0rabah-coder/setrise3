import 'package:flutter/material.dart';

/// Version-safe alpha helper compatible across all Flutter 3.x SDKs without
/// triggering `withOpacity` deprecation warnings.
extension ChatColorOpacity on Color {
  Color alphaFactor(double opacity) =>
      withAlpha((opacity.clamp(0.0, 1.0) * 255).round());
}

/// SetRise Aurora UI v4 monochrome semantic palette for the Chat feature.
///
/// Dark and Light modes are authored independently rather than inverting one
/// another. UI chrome stays strictly monochrome while user media preserves its
/// natural colors. Semantic cues (online, live, error, warning) remain compact.
@immutable
class ChatPalette {
  const ChatPalette({
    required this.brightness,
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceRaised,
    required this.surfaceOverlay,
    required this.outline,
    required this.outlineSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.actionPrimary,
    required this.onActionPrimary,
    required this.actionSecondary,
    required this.onActionSecondary,
    required this.bubbleOutgoing,
    required this.bubbleOutgoingBorder,
    required this.onBubbleOutgoing,
    required this.onBubbleOutgoingMuted,
    required this.bubbleIncoming,
    required this.bubbleIncomingBorder,
    required this.onBubbleIncoming,
    required this.onBubbleIncomingMuted,
    required this.replyBar,
    required this.scrim,
    required this.mediaScrim,
    required this.statusOnline,
    required this.statusLive,
    required this.statusError,
    required this.statusWarning,
    required this.statusSuccess,
    required this.pressedOverlay,
    required this.selectedOverlay,
    required this.focusRing,
    required this.unreadBadgeBg,
    required this.unreadBadgeFg,
  });

  final Brightness brightness;
  final Color canvas, surface, surfaceSubtle, surfaceRaised, surfaceOverlay;
  final Color outline, outlineSubtle;
  final Color textPrimary, textSecondary, textTertiary, textDisabled;
  final Color actionPrimary, onActionPrimary, actionSecondary, onActionSecondary;
  final Color bubbleOutgoing, bubbleOutgoingBorder, onBubbleOutgoing, onBubbleOutgoingMuted;
  final Color bubbleIncoming, bubbleIncomingBorder, onBubbleIncoming, onBubbleIncomingMuted;
  final Color replyBar, scrim, mediaScrim;
  final Color statusOnline, statusLive, statusError, statusWarning, statusSuccess;
  final Color pressedOverlay, selectedOverlay, focusRing;
  final Color unreadBadgeBg, unreadBadgeFg;

  bool get isDark => brightness == Brightness.dark;

  /// SetRise Obsidian Dark palette (Aurora UI v4).
  static const ChatPalette dark = ChatPalette(
    brightness: Brightness.dark,
    canvas: Color(0xFF08090B),
    surface: Color(0xFF101215),
    surfaceSubtle: Color(0xFF171A1E),
    surfaceRaised: Color(0xFF1F2227),
    surfaceOverlay: Color(0xFF252930),
    outline: Color(0xFF2B2F35),
    outlineSubtle: Color(0xFF1D2025),
    textPrimary: Color(0xFFF7F7F8),
    textSecondary: Color(0xFFA6A9B0),
    textTertiary: Color(0xFF777C85),
    textDisabled: Color(0xFF555B64),
    actionPrimary: Color(0xFFF7F7F8),
    onActionPrimary: Color(0xFF08090B),
    actionSecondary: Color(0xFF1F2227),
    onActionSecondary: Color(0xFFF7F7F8),
    bubbleOutgoing: Color(0xFF282C34),
    bubbleOutgoingBorder: Color(0xFF3A404B),
    onBubbleOutgoing: Color(0xFFF7F7F8),
    onBubbleOutgoingMuted: Color(0xFFB3B8C2),
    bubbleIncoming: Color(0xFF13161A),
    bubbleIncomingBorder: Color(0xFF23272E),
    onBubbleIncoming: Color(0xFFF7F7F8),
    onBubbleIncomingMuted: Color(0xFF9A9FA8),
    replyBar: Color(0xFFE2E4E9),
    scrim: Color(0xB8000000),
    mediaScrim: Color(0x9908090B),
    statusOnline: Color(0xFF32D583),
    statusLive: Color(0xFFFF453A),
    statusError: Color(0xFFFF453A),
    statusWarning: Color(0xFFF5A623),
    statusSuccess: Color(0xFF32D583),
    pressedOverlay: Color(0x18FFFFFF),
    selectedOverlay: Color(0x22FFFFFF),
    focusRing: Color(0xB3F7F7F8),
    unreadBadgeBg: Color(0xFFF7F7F8),
    unreadBadgeFg: Color(0xFF08090B),
  );

  /// SetRise Editorial Light palette (Aurora UI v4).
  static const ChatPalette light = ChatPalette(
    brightness: Brightness.light,
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFFAFAFB),
    surfaceSubtle: Color(0xFFF3F4F5),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceOverlay: Color(0xFFFFFFFF),
    outline: Color(0xFFE4E6E9),
    outlineSubtle: Color(0xFFEEF0F2),
    textPrimary: Color(0xFF111316),
    textSecondary: Color(0xFF60646C),
    textTertiary: Color(0xFF858A93),
    textDisabled: Color(0xFFB5BAC2),
    actionPrimary: Color(0xFF111316),
    onActionPrimary: Color(0xFFFFFFFF),
    actionSecondary: Color(0xFFF3F4F5),
    onActionSecondary: Color(0xFF111316),
    bubbleOutgoing: Color(0xFF111316),
    bubbleOutgoingBorder: Color(0xFF111316),
    onBubbleOutgoing: Color(0xFFFFFFFF),
    onBubbleOutgoingMuted: Color(0xFFB6BAC2),
    bubbleIncoming: Color(0xFFF3F4F5),
    bubbleIncomingBorder: Color(0xFFE4E6E9),
    onBubbleIncoming: Color(0xFF111316),
    onBubbleIncomingMuted: Color(0xFF60646C),
    replyBar: Color(0xFF111316),
    scrim: Color(0x8A000000),
    mediaScrim: Color(0x8008090B),
    statusOnline: Color(0xFF16A34A),
    statusLive: Color(0xFFDC2626),
    statusError: Color(0xFFDC2626),
    statusWarning: Color(0xFFD97706),
    statusSuccess: Color(0xFF16A34A),
    pressedOverlay: Color(0x0D111316),
    selectedOverlay: Color(0x14111316),
    focusRing: Color(0xB3111316),
    unreadBadgeBg: Color(0xFF111316),
    unreadBadgeFg: Color(0xFFFFFFFF),
  );
}

/// 4/8-point spacing ladder shared across chat lists, bubbles, and sheets.
abstract final class ChatSpacing {
  static const double xxs = 4, xs = 8, sm = 12, md = 16;
  static const double lg = 20, xl = 24, xxl = 32, xxxl = 40, huge = 48;
}

/// Consistent radius hierarchy communicating component role.
abstract final class ChatRadii {
  static const double badge = 8, chip = 10, control = 14;
  static const double bubble = 18, bubbleMinimal = 22;
  static const double media = 16, sheet = 24, pill = 999;
}

/// Layout metrics for consistent touch targets, avatars, and chat bars.
abstract final class ChatMetrics {
  static const double minTouchTarget = 44;
  static const double iconSizeSm = 18, iconSizeMd = 22, iconSizeLg = 24;
  static const double avatarXs = 32, avatarSm = 40, avatarMd = 50, avatarLg = 64, avatarXl = 88;
  static const double conversationRowMinHeight = 74;
  static const double headerHeight = 58;
  static const double maxBubbleWidthFraction = 0.78;
  static const double tabletMasterPaneWidth = 360;
  static const double tabletBreakpoint = 780;
  static const double swipeReplyThreshold = 56;
  static const double swipeReplyMaxOffset = 84;
  static const double lightboxDismissThreshold = 110;
  static const double doubleTapWindowMs = 280;
}

/// Compact, RTL/LTR-safe typography scale with tabular numerals for counters.
abstract final class ChatTypography {
  static const TextStyle displayTitle = TextStyle(
    fontSize: 24, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -0.35,
  );
  static const TextStyle screenTitle = TextStyle(
    fontSize: 18, height: 1.25, fontWeight: FontWeight.w700, letterSpacing: -0.2,
  );
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 15, height: 1.3, fontWeight: FontWeight.w600, letterSpacing: -0.1,
  );
  static const TextStyle body = TextStyle(
    fontSize: 15, height: 1.42, fontWeight: FontWeight.w400,
  );
  static const TextStyle bodyEmphasis = TextStyle(
    fontSize: 15, height: 1.35, fontWeight: FontWeight.w600,
  );
  static const TextStyle secondaryBody = TextStyle(
    fontSize: 13.5, height: 1.38, fontWeight: FontWeight.w400,
  );
  static const TextStyle metadata = TextStyle(
    fontSize: 12, height: 1.25, fontWeight: FontWeight.w500,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );
  static const TextStyle counter = TextStyle(
    fontSize: 11.5, height: 1.15, fontWeight: FontWeight.w600,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );
  static const TextStyle button = TextStyle(
    fontSize: 14, height: 1.2, fontWeight: FontWeight.w600,
  );
  static const TextStyle username = TextStyle(
    fontSize: 13, height: 1.25, fontWeight: FontWeight.w500, letterSpacing: 0.05,
  );
}
