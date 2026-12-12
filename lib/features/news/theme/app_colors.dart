/// Legacy News color aliases — fixed Aurora LIGHT values for unmigrated call sites.
///
/// Keep these static constants only for compatibility with older screens.
/// Migrated Rize / News UI must use [NewsAuroraPalette.of] instead.
/// Aurora is the single source of truth. Field names are kept so existing
/// call sites keep compiling.
library;

import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';


class NewsColors {
  NewsColors._();

  /// Aurora Light background #F7F8FA (was pure white).
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF10131A);
  static const Color textSecondary = Color(0xFF5C6370);
  static const Color textHint = Color(0xFFB0B5BF);

  static const Color border = Color(0xFFE4E7EC);
  static const Color divider = Color(0xFFE4E7EC);

  /// Aurora Light like #E63950 (was red #FF3B30).
  static const Color likeActive = Color(0xFFE63950);

  /// Aurora Light warning #C98A00 (was orange #FF9500).
  static const Color upvoteActive = Color(0xFFC98A00);

  /// Aurora Light warning #C98A00 (was yellow #FFD60A).
  static const Color saveActive = Color(0xFFC98A00);

  /// Aurora Light secondary #0FA3D9 (was blue #007AFF).
  static const Color accent = Color(0xFF0FA3D9);

  static const Color repost = Color(0xFF1E9A56);
}


/// Context-aware Aurora palette for migrated Rize / News widgets.
///
/// [NewsColors] above remains as a compatibility layer for legacy screens;
/// new and migrated widgets should use this palette so Dark and Light are
/// resolved from the active Theme rather than fixed Light constants.
class NewsAuroraPalette {
  const NewsAuroraPalette._(this._tokens);

  factory NewsAuroraPalette.of(BuildContext context) =>
      NewsAuroraPalette._(AuroraColors.ofContext(context));

  final AuroraColorTokens _tokens;

  Color get background => _tokens.background;
  Color get surface => _tokens.surface;
  Color get cardBackground => _tokens.surfaceVariant;
  Color get textPrimary => _tokens.textPrimary;
  Color get textSecondary => _tokens.textSecondary;
  Color get textHint => _tokens.textDisabled;
  Color get border => _tokens.divider;
  Color get divider => _tokens.divider;
  Color get accent => _tokens.secondary;
  Color get brand => _tokens.brandViolet;
  Color get likeActive => _tokens.like;
  Color get repost => _tokens.social;
  Color get saveActive => _tokens.brandViolet;
  Color get warning => _tokens.warning;
  Color get success => _tokens.success;
  Color get error => _tokens.error;
}
