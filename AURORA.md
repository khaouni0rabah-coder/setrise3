# Aurora UI v4.0 — Applied to SetRise 3 (`setrise3`)

Design-system spec: `aurora-ui-v4-consolidated-en__1__0_8uku.pdf`
(Aurora UI v4.0 Consolidated — SetRize · Minimal • Premium • Social • Smooth).
Applied 2026-12-01. Aurora is the single source of truth for colors,
type, motion, radius, elevation and state layers in this repo. Current
Hybrid Balanced roles: Silver/Graphite for structure, Cyan for interaction,
Violet for SetRise brand/selected states, Pink/Coral for social accents,
and Green/Amber/Red for semantic status. Filled warning/error surfaces use
paired contrast-safe foreground tokens. Content-derived media tint stays
local to media cards; it never recolors text or semantic controls.

> **Verification status: UNVERIFIED TO BUILD.** No Flutter/Dart SDK exists
> in this environment, so `flutter pub get`, `flutter analyze`, `flutter
> test` and any build were never run. What was verified instead: a brace /
> paren / bracket balance check over all 41 changed + 13 new Dart files
> (0 imbalances), a grep proving zero references to the discontinued /
> removed packages in Dart/YAML, and a check that every relative import
> in changed files resolves (one pre-existing miss — error #21 below).
> The two new pubspec dependencies (`google_fonts`, `shared_preferences`)
> still need `flutter pub get` to resolve.

---

## 1. Files created (13) — `lib/core/theme/`

| File | Spec section | Contents |
|---|---|---|
| `app_colors.dart` | 1, 7 | `AuroraColors.dark` / `.light` token sets (silver/graphite primary, cyan interaction, violet brand, social and semantic status tokens), `surfaceTone()` helper, state-layer opacities |
| `app_text_styles.dart` | 2 | All 11 roles in Inter via `google_fonts` (displayLarge … priceStrike) + `textTheme()` |
| `app_spacing.dart` | 6.3, 18 | 8pt grid: space4/8/12/16/24/32/48 + dense 16 / airy 24 |
| `app_radius.dart` | 6.4, 8, 18 | radiusCard 22, radiusCardLarge 24, radiusShop 18, radiusPill 999, `stadiumRadius(height) => height / 2`, squircle via `ContinuousRectangleBorder` |
| `app_motion.dart` | 3.1, 3.3 | micro 150 / standard 220 / emphasized 320 / bouncy 550ms, passive mount 250ms, image crossfade 200ms, 600ms spring ceiling + `AuroraSpringTimeout` |
| `app_physics.dart` | 3.2 | `CustomSnapPhysics` (mass 1, stiffness 180, damping 22; fling > 300 px/s), dating-swipe + archive thresholds, `AuroraBouncingScrollPhysics` |
| `app_effects.dart` | 5, 6, 7, 15.3–15.5 | Content-adaptive color engine (local dart:ui extraction in `compute()`, ImageProvider thumbnail sampling, HSL clamp L 10–18% / S ≤ 45%, cache, fallback gradient), adaptive media-card mixin, elevation0/1/2, hairline cards, glass scope (3 surfaces only), tonal elevation, state layers, skeleton shimmer, haptics |
| `app_icons.dart` | 4, 15.1 | Single-family icon sizing (24 / 26 nav / 18 small / 22 list-row), 44px min touch target, `AuroraIcon` filled-active helper; glyphs remain unboxed by default |
| `gallery_widget.dart` | 10 | One reusable Gallery: BouncingScrollPhysics + spring settle, dots (6px/6px gap), "n / m" counter pill beyond 6 images, aspect lock, zoom resets on swipe, shop thumbnail strip, chat 240px cap |
| `message_bubble.dart` | 12 | Asymmetric Claude-style bubbles (own = surfaceVariant + 10% primary tint, other = no bubble), 18px/4px radii, 78% max width, grouping (4px/16px), `AuroraTypingIndicator`, "Seen" caption |
| `sectioned_list_row.dart` | 13 | `SectionedListRow` (56px, 22px icon, 8% pressed overlay), `SectionedListHeader`, `SectionedListSection` |
| `app_theme.dart` | 1, 7, 8, 13.4, 15.5 | `AuroraTheme.dark()` / `.light()` (separate constants), `auroraThemeModeProvider` (Dark/Light/System, SharedPreferences key `aurora_theme_mode`, default System), Stadium buttons, 1.5px input borders + 10% focus ring |
| `aurora.dart` | 18 | Barrel export for the whole system |

### Current typography and icon presentation

- Inter is configured through `google_fonts` at runtime; `assets/fonts/`
  currently contains only `.gitkeep`, so no local TTF/OTF files are bundled.
  Flutter uses platform font fallback for Arabic glyphs not provided by Inter.
- Text colors are semantic roles (primary/secondary/brand-violet/cyan/social).
  A sampled media color may tint its card gradient or ambient accent only;
  it is never applied to text, so contrast remains stable.
- Theme-level `IconButton` backgrounds are transparent. Standalone Aurora
  glyphs use no decorative backplate; interactive controls keep a 44–48px
  hit area and show only transient interaction feedback.

## 2. Files modified

- **`pubspec.yaml`** — added `google_fonts: ^6.2.1`, `shared_preferences: ^2.3.0`;
  removed the `SFProDisplay` fonts block (see error #1).
- **`lib/app/app.dart`** — theme no longer forced dark: `theme:
  AuroraTheme.light()`, `darkTheme: AuroraTheme.dark()`, `themeMode` from
  the provider.
- **`lib/main.dart`** — `systemNavigationBarColor` black → Aurora
  background `#0B0F14`.
- **`lib/features/studio/theme/studio_colors.dart`** — all values remapped
  to Aurora tokens; class/field names kept (15 files import them).
  `accent` pink `#FF2D55` → silver `#E4E6EB`; `accentSecondary` purple →
  secondary `#4CC9F0`; `accentTertiary` → success; gradients →
  `[primary, secondary]`; added `liveStoryGradient` `[success, info]`,
  `onAccent` `#14161B`, `surfaceTone()`, space/radius aliases,
  `stadiumRadius()`. Timeline track colors kept as-is (functional colors).
- **`lib/features/studio/theme/studio_theme.dart`** — rebuilt on
  `AuroraTheme`; `StudioTheme.dark()` kept, `StudioTheme.light()` added.
- **`lib/features/studio/theme/studio_theme_provider.dart`** — now exposes
  the Aurora theme mode (`studioThemeModeProvider`) + a `ThemeData`
  provider (`studioThemeProvider`, name kept for compat).
- **`lib/features/studio/widgets/studio_button.dart`** — Stadium radius
  (height/2), 150ms micro press animation, primary foreground white →
  `onAccent` `#14161B` (contrast fix, error #12).
- **`lib/features/studio/widgets/timeline_widget.dart`** — playhead glow
  hardcoded pink → accent at 50% opacity (error #13).
- **`lib/features/studio/screens/audio_screen.dart:260`** — record-button
  icon white → `onAccent` (error #12).
- **`lib/features/studio/screens/auto_captions_screen.dart:121`** —
  selected ChoiceChip label white → `onAccent` (error #12).
- **`lib/features/studio/screens/export_screen.dart:130,148`** — two
  selected ChoiceChip labels white → `onAccent` (error #12).
- **`lib/features/studio/screens/editor_screen.dart:167`** — play/pause
  icon white → `onAccent` (error #12).
- **`lib/features/studio/entities/layer.dart:147`** — default font family
  `'SFProDisplay'` → `'Inter'` (error #16).
- **`lib/features/chat/screens/widgets/message_bubble.dart`** — rewritten
  to Aurora asymmetric bubbles on the real `Message` model (see §4).
- **`lib/features/settings/screens/settings_screen.dart`** — rebuilt with
  `SectionedListRow`: Account, Notifications, **Appearance** (Dark/Light/
  System dropdown wired to the theme-mode provider), Support, destructive
  Log Out / Delete Account section in error color.
- **15 per-feature theme files** — converted to thin Aurora aliases,
  public names kept: `chat/theme/colors.dart` (`ChatColors`),
  `comment/theme/app_colors.dart`, `date/theme/app_colors.dart`,
  `live/theme/app_colors.dart`, `map/theme/app_colors.dart`,
  `music/theme/app_colors.dart`, `news/theme/app_colors.dart` (maps to
  Aurora **Light** — the only light-themed feature),
  `post/theme/app_colors.dart`, `profile/theme/app_colors.dart`,
  `profile/theme/app_text_styles.dart`, `setrize/theme/app_colors.dart`,
  `setrize/theme/app_text_styles.dart`, `settings/theme/app_colors.dart`,
  `shar/theme/app_colors.dart`, `shop/theme/app_colors.dart`.
- **22 `package:setrise/…` import statements across 13 files** rewritten
  to `package:creator_studio/…` (see error #2). Files: chat (7),
  date (4), news (1), setrize (1).

## 3. Deliberately NOT done

- **No `palette_generator`.** The extraction library named in the spec is
  discontinued on pub.dev (verified 2026-12-01). Extraction is implemented
  locally with `dart:ui` pixel sampling inside `compute()` in
  `app_effects.dart` — same contract, zero new dependency.
- **No `figma_squircle`.** Squircle uses Flutter's built-in
  `ContinuousRectangleBorder`, with plain `RoundedRectangleBorder` as
  fallback.
- **No per-screen migration of all 887 Dart files.** Root `ThemeData` +
  tokens now govern the app, but **244 hardcoded `Color(0x…)` literals
  remain** across `lib/` (was 337 before this pass). Migrating each
  screen is a follow-up pass.
- **Full Story / Video / Person / Shop card widgets were not built.**
  Their values live in the tokens (`app_colors`, `app_radius`,
  `app_physics`, `AuroraGallery`, `AuroraMessageBubble`,
  `SectionedListRow`); no new card screen widgets were added.
- **The 6 remaining broken chat files were not reconciled** (error #3).
- **Missing model files were not created** (error #4).
- **No APK / build / test** — needs a machine with the Flutter SDK.

## 4. Errors found in the existing code

1. **`pubspec.yaml` — declared font files do not exist (build error).**
   The `fonts:` block declared `assets/fonts/SFProDisplay-Regular.ttf`,
   `-Medium.ttf`, `-Semibold.ttf`, `-Bold.ttf`. `assets/fonts/` contains
   only `.gitkeep`. **Fixed:** block removed; Inter loads at runtime via
   `google_fonts`.
2. **`package:setrise/…` imports vs pubspec name `creator_studio`.**
   22 files imported `package:setrise/...`, which cannot resolve because
   the package is named `creator_studio`. **Fixed:** all 22 rewritten to
   `package:creator_studio/`.
3. **Missing file `lib/features/chat/models/chat_models.dart`.**
   Imported by 7 files (`conversations_screen.dart:6`,
   `chat_app_bar.dart:5`, `conversation_tile.dart:5`,
   `message_bubble.dart:6`, `message_input_bar.dart:6`,
   `message_options_sheet.dart:6`, `reply_preview.dart:5`) for types
   `ChatMessage`, `MessageType`, `MessageStatus`, `MessageReaction`,
   `Conversation` — none of which exist anywhere in the repo. The real
   model is `Message` / `MsgType` / `MsgStatus` / `Reaction` /
   `Conversation` in `lib/features/chat/models/models.dart`.
   **Partially fixed:** `message_bubble.dart` was rewritten against the
   real model (and no file imports it, so zero call-site changes). The
   other 6 files still reference the missing file.
4. **Missing model/screen files** (imported, do not exist):
   - `lib/features/date/models/dating_profile_model.dart` — imported by
     `discover_tab.dart:5`, `matches_tab.dart:5`, `match_overlay.dart:5`,
     `swipe_card.dart:5`.
   - `lib/features/news/models/news_post_model.dart` —
     `news_post_card.dart:11`.
   - `lib/features/setrize/models/story_model.dart` — `stories_bar.dart:5`.
   - `lib/features/chat/screens/chat_screen.dart` —
     `conversations_screen.dart:7` (only `chat.dart`, which defines
     `ChatScreen`, exists).
5. **`Conversation.getMockConversations()` does not exist**
   (`conversations_screen.dart:20`). The real helper is the top-level
   `mockConversations()` in `lib/features/chat/data/conversations.dart`.
6. **`c.lastMessageStatus` does not exist** (`conversation_tile.dart:72,74`).
   `Conversation` has no such getter (only `lastMessage.status`).
7. **Duplicate class names in different libraries** (legal Dart, but a
   maintenance trap): `MessageBubble` in `lib/features/chat/widgets/
   bubble.dart` and in `lib/features/chat/screens/widgets/
   message_bubble.dart`; `ConversationTile` in `lib/features/chat/widgets/
   tile.dart` and in `lib/features/chat/screens/widgets/
   conversation_tile.dart`.
8. **127 junk placeholder files** named `.gitkeep1` … `.gitkeep6` under
   `lib/features/*/{controllers,data,models,screens,services,theme}/`
   (e.g. `lib/features/alerts/screens/.gitkeep1`). Harmless noise.
9. **6 empty 1-byte docs:** `docs/api.md`, `docs/architecture.md`,
   `docs/database.md`, `docs/features.md`, `docs/notes.md`,
   `docs/roadmap.md`.
10. **Stray files with meaningless names:** `android/go` (2 bytes, content
    `gi`) and `ios/ggg` (3 bytes, content `g`).
11. **Old message-bubble mount animation violated the spec:**
    elastic scale-in (`Curves.elasticOut`, 180ms). Aurora passive mount is
    250ms fade + translateY, never scale/bounce. **Fixed.**
12. **White-on-silver contrast failures** (Aurora `accent` is silver
    `#E4E6EB`, not the old pink): `studio_button.dart` primary label/icon,
    `auto_captions_screen.dart:118-121` selected ChoiceChip label,
    `export_screen.dart:128-130,146-148` two selected ChoiceChip labels,
    `editor_screen.dart:162-167` play/pause icon on the accent circle,
    `audio_screen.dart:250-260` record-button icon on the accent circle.
    **All fixed** to `StudioColors.onAccent` (`#14161B`).
13. **Hardcoded pink playhead glow** `Color(0x80FF2D55)` in
    `timeline_widget.dart` (~line 250). **Fixed** to accent at 50%.
14. **Theme forced dark:** `app.dart` used `ThemeMode.dark` with
    `theme == darkTheme`. **Fixed** to the persisted mode provider.
15. **`main.dart` — `systemNavigationBarColor: Colors.black`.** **Fixed**
    to Aurora background `#0B0F14`.
16. **`layer.dart:147` — `@Default('SFProDisplay') String fontFamily`.**
    **Fixed** to `'Inter'`.
17. **Old pink/purple accents in the studio theme:** `accent #FF2D55`,
    `accentSecondary #A855F7`, gradients pink→purple→blue. **Remapped**
    to Aurora silver/secondary (see §2).
18. **`studio_theme_provider.dart` returned a fixed dark `ThemeData`**
    with no mode support. **Replaced** with the Aurora mode provider.
19. **Docs in `docs/` are empty placeholders** (see #9) — no architecture
    documentation actually exists despite the filenames.
20. **`assets/fonts/` is listed in `pubspec.yaml` assets** but contains
    only `.gitkeep` — harmless, kept.
21. **Pre-existing broken relative import (not touched by this pass):**
    `lib/features/studio/screens/export_screen.dart` imports
    `../state/pending_import.dart`, and
    `lib/features/studio/state/pending_import.dart` does not exist.

## 5. What still needs a Flutter SDK to verify

- `flutter pub get` — must resolve `google_fonts ^6.2.1` and
  `shared_preferences ^2.3.0` (and confirm no version conflict with the
  existing 40+ dependencies).
- `flutter analyze` — type-check all new/changed files (in particular the
  `AuroraTextStyles.textTheme()` overrides, the `AuroraGallery`
  `InteractiveViewer` wiring, and `AuroraTheme`'s `WidgetStateProperty`
  usage).
- `flutter test` / build — the repo has no `test/` directory at all.
- Runtime behaviour: theme-mode persistence round-trip, Gallery zoom
  reset, message grouping, content-adaptive extraction on real images.
- The 6 files in error #3 and the 4 files in error #4 still cannot
  compile until their missing models/screens are reconciled — that is a
  separate fix, not an Aurora issue.

---

## Phase 2 — All-screens color migration (2026-12-01)

One pass over every hardcoded `Color(0x...)` literal outside `lib/core/theme/`,
file by file, without changing logic, widget structure, layout, strings or names.
No push was made in this phase; the push is the parent's job.

### Scope and totals

- **37 files changed** (36 via the migration script + 1 helper addition).
- **200 color replacements** (198 scripted + 2 manual fixes for two rules whose
  expected-count assertion failed on a substring miscount).
- **Remaining `Color(0x...)` literals outside `lib/core/theme/`: 0.**
  The 35 literals still inside `lib/core/theme/` are the token definitions
  themselves (`app_colors.dart`, `studio_colors.dart` aliases) — by design.
- **Remaining `SFProDisplay` references: 0.**
- **Button radius:** 2 of 17 `Radius.circular(18)` occurrences changed to
  Stadium; 15 left (see below).

### One helper added (the only change inside `lib/core/theme/`)

`lib/core/theme/app_colors.dart` gained a single static helper:

```dart
static AuroraColorTokens ofContext(BuildContext context) =>
    of(Theme.of(context).brightness);
```

Use it in build methods; use `AuroraColors.dark` / `.light` directly in const
expressions, static consts, default values and model/data files.

### Migration policy

- **Non-const build expressions:** `AuroraColors.ofContext(context).*`
  (dropping `const` only on the immediately enclosing leaf).
- **Const expressions** (static const, const constructors, default values,
  model/data files, gradient lists): `AuroraColors.dark.*` — const-safe, zero
  structural change. Known limitation: const leaf widgets (e.g. mock-data
  palettes, `vip_system_model` badge colors, `templates_data` template colors)
  resolve the **dark** tokens, so they do not flip in light mode. This is
  documented, not hidden; fixing it needs the widgets made non-const, which
  is a structural change out of scope for this pass.
- **Chromatic tokens** (primary / secondary / like / success / warning / error /
  info) are brightness-aware via `ofContext` where possible.
- **Alpha literals** (`0x80...`, `0x29...`, `0x40...`, `0x12...`, `0x0D...`,
  `0x66...`, etc.) were replaced by the token plus `.withOpacity(...)` with
  the exact same alpha value.
- **Import added** where missing (30 files): a single
  `import 'package:creator_studio/core/theme/aurora.dart';` after the last
  Flutter import. Skipped only for the 3 files that already import
  `core/theme/app_colors.dart` directly (`chat message_bubble.dart`,
  `chat/theme/colors.dart`, `studio_colors.dart`). No duplicate imports.

### Per-file replacement counts

| File | Replacements |
| --- | --- |
| `lib/features/studio/theme/studio_colors.dart` | 29 |
| `lib/features/chat/screens/widgets/chat_app_bar.dart` | 16 |
| `lib/features/chat/screens/widgets/conversation_tile.dart` | 15 |
| `lib/features/date/screens/tabs/matches_tab.dart` | 13 |
| `lib/features/profile/screens/profile_screen.dart` | 13 |
| `lib/features/shar/screens/widgets/share_sheet.dart` | 12 |
| `lib/features/chat/screens/widgets/message_input_bar.dart` | 11 |
| `lib/features/chat/screens/widgets/message_options_sheet.dart` | 7 |
| `lib/features/date/screens/widgets/swipe_card.dart` | 7 |
| `lib/features/studio/entities/layer.dart` | 6 |
| `lib/features/studio/widgets/filters_panel.dart` | 6 |
| `lib/features/chat/screens/widgets/reply_preview.dart` | 5 |
| `lib/features/date/screens/widgets/match_overlay.dart` | 5 |
| `lib/features/post/data/templates_data.dart` | 5 |
| `lib/features/setrize/models/post_model.dart` | 5 |
| `lib/features/chat/screens/conversations_screen.dart` | 4 |
| `lib/features/date/screens/tabs/discover_tab.dart` | 4 |
| `lib/features/date/screens/widgets/action_buttons.dart` | 4 |
| `lib/features/home/screens/widgets/create_sheet.dart` | 4 |
| `lib/features/live/models/vip_system_model.dart` | 4 |
| `lib/features/shar/screens/share_sheet.dart` | 3 |
| `lib/features/user/screens/user_preview_sheet.dart` | 3 |
| `lib/features/user/screens/widgets/user_preview_sheet.dart` | 3 |
| `lib/features/news/screens/widgets/news_post_card.dart` | 2 |
| `lib/features/setrize/screens/post_card.dart` | 2 |
| `lib/features/setrize/screens/widgets/top_bar.dart` | 2 |
| `lib/features/chat/screens/call.dart` | 1 |
| `lib/features/chat/screens/wallpaper.dart` | 1 |
| `lib/features/chat/screens/widgets/message_bubble.dart` | 1 |
| `lib/features/chat/theme/colors.dart` | 1 |
| `lib/features/home/screens/main_screen.dart` | 1 |
| `lib/features/home/screens/widgets/top_bar.dart` | 1 |
| `lib/features/post/screens/gallery_screen.dart` | 1 |
| `lib/features/post/widgets/publish_button.dart` | 1 (+ radius) |
| `lib/features/shar/models/share_data.dart` | 1 |
| `lib/features/studio/widgets/preview_canvas.dart` | 1 |
| `lib/core/theme/app_colors.dart` | 0 (helper only) |

### Ambiguous-literal decisions

- **`0xFFFF2D55` (old pink accent, 9 sites):** `like` for heart/love
  contexts (Story quick-share icon, dating header gradient, Like overlay
  gradient); `primary` for primary actions (share-sheet CTA background,
  date header text gradient). Each site is listed in the migration script
  (`/tmp/migrate_phase2.py`).
- **`0xFFFFFFFF` (white, 8 sites):** `textPrimary` for text/icons on dark
  (chat app-bar name, conversation-tile name, message-input text);
  `surface` for light backgrounds (conversation-tile row, message-input row,
  message-options sheets, `_AttachBtn` circle); `onPrimary` for text on a
  primary-tinted badge (unread count). One site kept its existing
  `Colors.white` send icon on the blue send button (icon on a chromatic
  background — correct as-is).
- **`0xFF2E3643` (own-bubble gray):** NOT replaced by a flat token. Both
  `chat/theme/colors.dart` (`ChatColors.outgoing`) and
  `chat/screens/widgets/message_bubble.dart` now compute it as
  `Color.alphaBlend(primary.withOpacity(0.10), surfaceVariant)` — the
  precomputed value is exactly #2E3643, and the bubble now tracks the theme
  instead of a frozen hex. `ChatColors.outgoing` changed from
  `static const Color` to a `static Color get` — both call sites
  (`bot_chat.dart:44`, `bubble.dart:23`) are non-const ternaries, so this
  is safe.
- **`0xFFFF3B30` (iOS red, 24 sites):** `error` everywhere, including the
  dating "unread" badge and the end-call button.
- **`0xFF007AFF` (iOS blue, 22 sites):** `secondary` everywhere, except the
  conversation-tile unread badge, which is `primary` per spec §9.3.
- **`0xFF34C759` (green, 14 sites):** `success` everywhere — except the
  dating Like button (heart icon), which is `like` (red) per spec: a heart
  is a like, not a success state.
- **`0xFF6C63FF` (legacy purple accent):** originally mapped to `secondary` during the Aurora migration. Current SetRise branding uses the separate, curated `brandViolet` token; it is not the old accent value.
- **`0xFFFF6584` / `0xFFFF4D6D` / `0xFFFF375F` (pinks):** `like`.
- **`0xFF4CC9F0` / `0xFF64D2FF` (cyans):** `secondary` (already Aurora).
- **`0xFFFF9500` / `0xFFFFD60A` / `0xFFF4B400` (orange/yellow):** `warning`.
- **`0xFF2ECC71`:** `success`. **`0xFFEB4D4B`:** `error`.
- **Mock dark-tint palettes** (`swipe_card` fallback, `gallery_screen`,
  `profile_screen` grids, `post_model`): the 5–12 near-black tints
  (`0xFF1A0A2E`, `0xFF0A1628`, `0xFF1A0A0A`, `0xFF0A1A0A`, `0xFF1A1A0A`,
  `0xFF2E0A1A`, `0xFF0A2E2E`, `0xFF2E1A0A`, `0xFF001A2E`, `0xFF3A1A2E`,
  `0xFF1A3A2E`, `0xFF2E2E1A`) were flattened to `surfaceVariant` /
  `background`. Spec-compliant; the old per-card hue variety is lost.
  Noted, not hidden.
- **`0xFF1A1A2E`, `0xFF16213E`, `0xFF0F3460`, `0xFF533483`** (wallpaper
  gradient): flattened to `surfaceVariant` / `surface` — the gradient is
  now tonal, not chromatic.
- **`0xFFAAB2C5`:** `textSecondary`. **`0xFF8E8E93`:** `textSecondary` for
  text/icons, `divider` for borders/separators. **`0xFFE5E5EA`:**
  `divider`. **`0xFFF2F2F7`:** `surfaceVariant` / `background`.
  **`0xFFE4E6EB`:** `primary`. **`0xFF0D0D0D` / `0xFF000000`:**
  `background`. **`0xFF111111`:** `textPrimary` (light-mode text on a
  light sheet). **`0xFF1A0A0A` / `0xFF1A1A0A`:** `surfaceVariant`.
- **`0xFF4A4A4A` / `0xFF2A2A2A`** (filters_panel "None"/default filter
  swatches): `surfaceVariant` / `background` — the swatches are now tonal.
  The other filter swatches were already Aurora tokens and were untouched.
- **`0xFF3A3A3C`** (match_overlay handle): `divider`.
- **`0xFF4FC3F7`** (sent-status tick): `secondary`.
- **`0xFF0A0A0A`** (layer caption shadow): `background` with opacity
  preserved.

### Button radius — 2 changed, 15 left

Changed to Stadium (`AuroraRadius.stadiumRadius(56)`):

- `lib/features/post/widgets/publish_button.dart:22` — 56px "Publish Now"
  button.
- `lib/features/shar/screens/widgets/share_sheet.dart:179` — 56px
  "Share to Profile" button.

Left at `Radius.circular(18)` (15 occurrences — all cards, bubbles, input
fields or list rows, where 18 is correct per spec):

- `chat/screens/bots/bot_chat.dart:45` (bubble), `chat/screens/widgets/
  message_bubble.dart:228-229` (bubble corners),
  `chat/widgets/bubble.dart:24` (bubble), `chat/widgets/contact_card.dart:16`
  (card), `chat/widgets/location_message.dart:13` (message card),
  `chat/widgets/poll_message.dart:21` (message card),
  `date/screens/tabs/matches_tab.dart:188` (match card),
  `news/screens/widgets/news_post_card.dart:171` (news card),
  `setrize/screens/post_card.dart:1088, 1148` (post cards),
  `shar/screens/share_sheet.dart:267, 310` (sheet cards),
  `shar/screens/widgets/share_sheet.dart:122, 141` (note field, preview card).

### Deliberately left unchanged

- **`Colors.white` / `Colors.black` named colors:** only the enumerated
  safe cases inside the 35 files were replaced (text/icons on dark,
  light backgrounds, badge text, online-dot rings, `_AttachBtn` circle).
  **261 occurrences remain inside the edited files** (590 repo-wide),
  almost all translucent overlays on dark media screens
  (`Colors.white.withOpacity(...)`, `Colors.black.withOpacity(...)`,
  `Colors.white38`, shadow colors, gradient stops). Mass replacement
  would have risked const-cascade breakage and wrong light-mode values;
  they are correct as dark-screen overlays and are listed here as skipped,
  not missed.
- **Pre-existing errors were not fixed** (per the brief): the 6 broken
  chat files and 4 missing model files from Phase 1 errors #3/#4, the
  `export_screen.dart` broken import, and the `discover_tab.dart` /
  `match_overlay.dart` pre-existing checker artifacts (see below).
- `lib/core/theme/` files were not touched except the one `ofContext`
  helper in `app_colors.dart`.

### Defect found and fixed during verification

The first balance check after migration flagged 10 files. Investigation
showed 16 real defects, all of the same kind: when a `Color(0x...)` was
replaced by `AuroraColors.ofContext(context).<token>`, the `)` that had
closed `Color(` was kept as well as the `)` closing `ofContext(` — one
extra `)` per site, in 6 files (`chat_app_bar`, `conversation_tile`,
`message_input_bar`, `swipe_card`, `create_sheet`, share-sheet widget).
All 16 were fixed by removing exactly the one extra `)` at each site.
The remaining imbalances in `profile_screen`, `post_card`, share-sheet
(screens), `discover_tab` and `match_overlay` were checker artifacts from
`${...}` string interpolation (the naive checker strips strings without
handling interpolation); a Dart-aware checker that parses comments,
strings and `${...}` nesting reports **all 37 files balanced**.

### Verification performed (read-only)

- Dart-aware brace/paren/bracket balance over all 37 edited files: **0
  imbalances**.
- Grep: `Color(0x` outside `lib/core/theme/` = **0**;
  `SFProDisplay` = **0**; `palette_generator` / `figma_squircle` = **0**.
- Grep: every file using `AuroraColors` / `AuroraRadius` imports either
  `core/theme/aurora.dart` or `core/theme/app_colors.dart`; **0 duplicate**
  imports; **0 missing** imports.
- `StudioColors` fields are still `static const` (Phase 1's Aurora remap),
  so the two `const TextStyle(color: StudioColors.textPrimary)` usages
  (`studio_router.dart:72`, `image_editor_screen.dart:51`) still compile.
- `ChatColors.outgoing` is now a getter; both call sites are non-const.
- `flutter analyze` / build were **not** run (no Flutter SDK in this
  environment) — see §5.

### What still needs a Flutter SDK to verify (Phase 2 additions)

- `flutter analyze` on the 37 changed files — in particular:
  `AuroraColors.ofContext(context)` is used only where `context` is in
  scope (build methods and `State` methods); this was checked by reading
  each site, but only the analyzer proves it.
- `flutter pub get` + build (unchanged from §5) — plus confirmation that
  the `ofContext` helper and the `ChatColors.outgoing` getter change
  introduce no new diagnostics.
- Light-mode visual check: const leaf widgets (mock palettes, model badge
  colors, template colors) resolve dark tokens and will not flip in light
  mode until they are made non-const — a follow-up, not a Phase 2 defect.

---

## Phase 3 — Aurora card widgets (Story / Video / Person / Shop), built + wired (2026-12-01, unpushed)

All four card widgets from spec §9 were built fully and wired into the
screens whose data model fits. No logic, data model, or navigation was
changed; no public widget was renamed; no push was made (push is the
parent's job). The code is still unbuilt/unverified — no Flutter SDK.

### New files (5)

| File | Widget | Spec |
|---|---|---|
| `lib/core/widgets/aurora_cards.dart` | Barrel + shared helpers | §9 / §17 |
| `lib/core/widgets/story_card.dart` | `AuroraStoryCard` | §9.1 |
| `lib/core/widgets/video_card.dart` | `AuroraVideoCard`, `AuroraVideoAction`, `AuroraVideoActionColumn`, `AuroraVideoDescription` | §9.2 |
| `lib/core/widgets/person_card.dart` | `AuroraPersonCard` | §9.4 |
| `lib/core/widgets/shop_card.dart` | `AuroraShopCard` | §9.5 |

Shared helpers (`aurora_cards.dart`): `AuroraFormatters.formatCount`
(1,200 → "1.2K", 15,000 → "15K", 1,200,000 → "1.2M", <1,000 as-is)
and `AuroraBrokenImage` (§17: surfaceVariant bg + 32px broken-image
icon, textSecondary). All four cards are exported from
`aurora_cards.dart` and from the `lib/core/theme/aurora.dart` barrel
(`export '../widgets/aurora_cards.dart';`).

**Story Card (§9.1):** 104x150, squircle 22, 3px gradient ring
(primary → secondary, 135°) + 4px solid textPrimary dot top-right
when unviewed; viewed = divider color, no gradient, no dot (the dot's
absence is the second, non-color cue); live = success → info gradient
+ 14px pulsing like-color dot top-right (1.5s); bottom gradient
adaptive (`AuroraContentColor.bottomGradient`) or fallback; name pill
overline, rgba(background, 0.55) + 6px blur, padding 9/5, 8px margin;
status badge 14px, 8px margin; 200ms linear image crossfade; `isOwn`
variant (40px primary + button). Props: image/imageUrl, name,
isViewed, isLive, isOwn, onTap, optional `contentColor` (raw —
clamped inside the card; no automatic network fetching).

**Video Card (§9.2):** edge-to-edge full screen, no radius; action
column right: avatar 36px + 2px primary ring + adaptive glow
(`avatarGlow`, 7% opacity, 8px blur) when a content color is given,
20px gaps, Like → Comment → Save → Share, icon 30px in 44px touch
targets, counter caption/textPrimary 4px below, `formatCount`;
description: username + age, location pin 14 + caption white 90%,
bodyMedium maxLines 2 + "...more" (expands inline on tap);
background gradient rgba(0,0,0,0.6) → transparent at 40% height;
double-tap like: heart 120px at the tap point clamped 32px from any
edge (`AuroraPhysics.doubleTapHeartEdgeClamp`), 0 → 1.3 → 1.0,
elasticOut 600ms (`AuroraMotion.doubleTapLike` + `bouncyCurve`),
medium haptic at start, color via `likeBurst(like, clamped)` when a
content color is present, `onDoubleTap` else `onLike` when not liked;
multi-photo posts use `AuroraGallery` in place of a single image. The
video player itself is out of scope — the card takes a `child` (video
surface) or image provider(s); no player was invented.

**Person Card (§9.4):** 3:4 ratio, squircle 24, elevation1 shadow;
photos via shared `AuroraGallery` (external controller +
`NeverScrollableScrollPhysics` in interactive mode — the card swipe
owns the horizontal drag; photos flip by tapping the left/right third
of the top 55%, handled in the card's `onTapUp` by position, NOT by
nested detectors, because a nested tap would also fire the card's
`onTap`); bottom gradient rgba(0,0,0,0.8) → transparent at 45% or
adaptive; name + age 22px Bold white + 6px gap + verified icon +
pulsing 8px success online dot (2s, scale 1 → 1.4 → 1); location
bodyMedium white 90% + pin 14; slots `leadingBadge` / `trailingBadge`
/ `topCenterBadge` / `belowLocation`; tap scale 1 → 1.03, 150ms
easeOut. Interactive mode owns the drag: rotation =
(dragX / screenWidth) × 15° (max 15, `AuroraPhysics.swipeRotation`),
LIKE/NOPE stamps fade in after 40px (`swipeStampOpacity`), release
threshold `datingReleaseThreshold` (min 35% of card width, 150px) or
velocity > 800px/s → fling-off in the drag's direction (duration from
distance/speed, clamped 150–600ms, easeOut), below threshold →
spring-back (`swipeSpringBack`, mass 1 / stiffness 300 / damping 20)
with the 600ms hard ceiling (`AuroraMotion.springCeiling`). External
mode (`interactive: false`) adds no detectors and renders rotation +
stamps from `externalDragOffset` only. Note: Gallery double-tap zoom
only works in the card's center third — the photo tap zones consume
taps on the sides.

**Shop Card (§9.5):** 2-column grid, 1:1 image, squircle 18, hairline
border (1px divider @ 60% Dark / full in Light); text area 12px
padding; name bodyMedium SemiBold maxLines 1; 5 stars @ 12px (filled
warning, empty divider) + numeric rating + review count; price style
+ priceStrike original alongside; discount badge top-left, warning
bg (never like-red), white overline text; floating 40px circle cart
button, primary bg + onPrimary icon, 550ms elasticOut bounce
(TweenSequence 1 → 1.3 → 1.0 over `AuroraMotion.bouncy`) + medium
haptic, required `onAddToCart`; shop top edge 2px clamped-color @ 40%
when a content color is given (inline, equivalent to
`AuroraContentColor.shopTopEdge`); image failure → `AuroraBrokenImage`.

### Changed files (11)

- `lib/core/theme/aurora.dart` — one line: exports
  `../widgets/aurora_cards.dart`.
- `lib/core/theme/gallery_widget.dart` — additive only: optional
  `controller` (`PageController?`) and `physics` (`ScrollPhysics?`)
  params on `AuroraGallery`; `_ownsController` tracking so an external
  controller is never disposed. Defaults preserve existing behavior.
- `lib/features/shop/widgets/product_card.dart` — rebuilt on
  `AuroraShopCard`, same public constructor (`ProductCard({required
  product})`, optional `onAddToCart` added). The catalogue has no real
  photos — `ProductModel.images` holds emoji stand-ins — so the emoji
  is passed as `imagePlaceholder` (48px). Discount badge computed
  from `oldPrice` ("-X%"). Tap still navigates to
  `ProductDetailScreen`. No cart system exists in the repo: when the
  parent supplies no `onAddToCart`, tapping the cart button shows a
  SnackBar ("<name> added to cart") instead of doing nothing.
- `lib/features/shop/screens/` (8 files) — `childAspectRatio: 0.75`
  → **0.62** in every grid using `ProductCard`: `category_screen`,
  `daily_deals_screen`, `flash_sale_screen`, `recommended_screen`,
  `shop_home_screen`, `trending_now_screen`, `user_shop_screen`,
  `wishlist_screen`. Computed: the card needs image width W + ~89px
  of text area; at 0.75 the cell height (1.33W) overflows by ~42px at
  W≈174; 0.62 gives 1.61W, safe. `SellerProductCard` is a row widget,
  not a grid card — not wired.
- `lib/features/date/screens/widgets/swipe_card.dart` — `_buildCard`
  now returns `AuroraPersonCard` in **external mode**
  (`interactive: false`, `externalDragOffset: _dragOffset`):
  SwipeCard keeps its gesture controller as the source of truth for
  swipe state and the card renders rotation + LIKE/NOPE stamps only,
  so the two never fight. The card's own `Transform` applies the
  offset/rotation, so SwipeCard's build no longer wraps it in its own
  `Transform.translate`/`rotate` (only its fade `Opacity` remains).
  Threshold/velocity now come from `AuroraPhysics`
  (`datingReleaseThreshold`, `datingFlingVelocity`); the previously
  unused `_ctrl` (300ms) now drives spring-back via
  `SpringSimulation(swipeSpringBack, 0, 1, v)` with the 600ms ceiling
  timer (previously the card snapped back instantly). Super-like
  (upward swipe) kept, via the card's `topCenterBadge` slot; BOOST
  badge → `leadingBadge`, compatibility % pill → `trailingBadge`,
  job row + interest chips (max 4) → `belowLocation`. Public API
  unchanged (`profile`, `isTop`, `onLike`, `onNope`, `onSuperLike`).

### Deliberately NOT wired (with reasons)

- **Story bar** (`lib/features/setrize/screens/widgets/stories_bar.dart`):
  `lib/features/setrize/models/story_model.dart` does not exist
  (Phase 1 error #4), so `SetrizeStoriesBar` is unused dead code that
  imports a missing file; and it is a 58px circle-avatar rail (88px
  high), not the 104x150 rectangular Aurora Story Card — there is no
  story data model to map onto the card. Left untouched.
- **Video feed** (`SetScreen` → vertical `PageView` of `PostCard`s):
  there is no real video player anywhere in the repo
  (`VideoPlayer`/`video_player` appears nowhere in setrize/home/
  player; `lib/features/player/` has only empty dirs), and `PostCard`
  is heavily custom — horizontal swipe-to-dismiss (threshold 22% of
  width or velocity > 850, rotation (dragX/width)×0.08), dynamic color
  background (`PostModel.backgroundColor`), 700ms elasticOut
  star-burst double-tap heart, action bar (Like/Comment/Boost/
  music-disk/Share/Info), bottom info with Follow, info/message
  sheets. Replacing it with `AuroraVideoCard` would break Boost,
  music-disk, Info, and the dismiss behavior. `AuroraVideoCard` was
  built fully standalone instead; wiring it into the feed is a
  follow-up that needs a real video surface and a decision on which
  `PostCard` behaviors to keep.
- **`DateStoryModel`** (date feature): emoji avatar/mediaUrls — not a
  fit for the rectangular Story Card. Skipped.
- **Story/Video/Person/Shop card widgets as separate files** were
  built; no screen was forced onto a card whose data did not fit.

### Defects found and fixed during Phase 3

- `person_card.dart`: three defects in the first draft — (1) the photo
  tap zones were zero-width `Positioned` placeholders (non-functional);
  (2) an `Opacity` wrapper that always evaluated to 1.0; (3)
  `_flingOff` added a new listener to `_springController` on every
  call, accumulating listeners, and the shared `_onSpringTick`
  listener fought the fling animation. Fixed by rewriting the file:
  one controller + one listener + one `_springTween` drives both
  spring-back and fling-off (`_springIsFling` distinguishes them),
  photo flipping moved to `onTapUp` by tap position, dead `Opacity`
  removed, `_PhotoTapZone` deleted.
- `video_card.dart`: a junk zero-height `Positioned` placeholder block
  was removed during writing (one line too many was deleted by the
  cleanup and the `Positioned(` line restored — the top-scrim block
  was re-read and reads correctly), and a redundant ternary was
  simplified.
- Two API names used in early drafts did not exist and were corrected
  before verification: `AuroraMotion.doubleTapHeart` →
  `AuroraMotion.doubleTapLike` (+ `bouncyCurve` for the elasticOut),
  and the bottom-sheet radius token does not exist (the description
  expands inline instead, no sheet).

### Verification performed (read-only)

- Dart-aware brace/paren/bracket balance (string/comment-stripping
  counter that also blanks `${...}` interpolations) over all 17
  new/changed files: **0 imbalances**. Note: the simpler counter
  falsely flagged `swipe_card.dart` (4 extra `(`, 3 extra `[`, 1
  extra `{`) because it strips `//` comments before strings; the
  interpolation-aware counter shows it balanced (137/137, 4/4, 27/27).
- Grep: `palette_generator` / `figma_squircle` / `SFProDisplay` = **0**
  in new/changed files; `Color(0x...)` = **0** in the four wired
  screens (`stories_bar`, `post_card`, `swipe_card`, `product_card` +
  the 8 shop grids).
- Every import in the new files resolves: `flutter`,
  `dart:async`/`dart:math`/`dart:ui`, relative paths that exist
  (`../theme/*`, `product_detail_screen.dart`,
  `../models/product_model.dart`), and
  `package:creator_studio/...` paths that exist — except the
  pre-existing `package:creator_studio/features/date/models/
  dating_profile_model.dart` import in `swipe_card.dart`, which was
  already broken before Phase 3 (Phase 1 error #4) and was kept
  unchanged.
- Every theme API used was checked against the actual files:
  `AuroraColors.ofContext` + tokens, `AuroraTextStyles` (incl.
  `username`), `AuroraRadius` (incl. `squircleBorder`,
  `stadiumRadius`), `AuroraMotion` (`doubleTapLike` 600ms,
  `bouncy`/`bouncyCurve`, `springCeiling`, `livePulse`,
  `onlinePulse`), `AuroraPhysics` (`swipeRotation`,
  `swipeStampOpacity`, `datingReleaseThreshold`,
  `datingFlingVelocity`, `swipeSpringBack`,
  `doubleTapHeartEdgeClamp` = 32), `AuroraContentColor` (`clamp`,
  `bottomGradient`, `fallbackBottomGradient`, `avatarGlow` returns a
  single `BoxShadow` — wrapped in a list at the call site,
  `likeBurst(likeRed, clamped)` takes two args),
  `AuroraGallery` (`controller`/`physics` params added in this phase),
  `AuroraIcons` (`videoActionSize`, `minTouchTarget`, `storyBadge`),
  `AuroraElevation.elevation1`, `AuroraHaptics.medium()`.

### Pre-existing errors hit while reading (not fixed)

- `lib/features/setrize/models/story_model.dart` missing (Phase 1
  error #4) — blocks any Story Card wiring and makes
  `SetrizeStoriesBar` dead code.
- `lib/features/date/models/dating_profile_model.dart` missing
  (Phase 1 error #4) — `swipe_card.dart` and `discover_tab.dart`
  (which uses `SwipeCard` + `DatingProfile.mockProfiles()`) do not
  compile today for this pre-existing reason; the Phase 3 wiring
  changes no imports and no public API, so it adds no new breakage.
- No real video player in the repo; `lib/features/player/` is empty
  dirs — the Video Card is standalone until a video surface exists.

### What still needs a Flutter SDK to verify (Phase 3 additions)

- `flutter pub get` (must resolve `google_fonts` /
  `shared_preferences` against 40+ existing deps) + `flutter analyze`
  on the 5 new widget files, the 2 rewritten files
  (`swipe_card.dart`, `product_card.dart`), the 8 grid files, and
  `aurora.dart` / `gallery_widget.dart`.
- Runtime behavior, all unverified: swipe spring-back/fling-off and
  the 600ms ceiling on the Person Card (and the same physics via the
  SwipeCard controller); double-tap heart position clamp (32px) and
  the 0 → 1.3 → 1.0 elasticOut over 600ms; Gallery photo flipping by
  tap in the Person Card; cart-button bounce (550ms elasticOut) on the
  Shop Card; the 8 shop grids at `childAspectRatio: 0.62` with real
  content (no overflow); Story Card ring/dot states; light-mode
  rendering of all four cards.

## Chat merge — Victor's fixed chat files merged with Aurora (2026-12-02)

Victor supplied 14 "fixed chat files" and chose to merge the structural
fixes with the Aurora work instead of overwriting it.

### Created (2)
- `lib/features/chat/models/chat_models.dart` — barrel + typedef aliases
  (ChatMessage/MessageType/MessageStatus/MessageReaction/ChatUser).
  Bug in the supplied version fixed: typedefs need `import 'models.dart';`
  in addition to `export 'models.dart';` (export alone does not bring
  names into the file's own scope). This resolves the 6 chat files that
  imported the missing chat_models.dart (Phase 1 error #3).
- `lib/features/chat/screens/archived.dart` — ArchivedScreen, which
  inbox.dart already imported but did not exist. Uses ChatColors
  (Aurora aliases), ConversationTile from widgets/tile.dart and
  ChatScreen(conversation:) from chat.dart — signatures verified.

### Merged / modified (6)
- `lib/features/chat/models/models.dart` — superset merge. Current file
  already had copyWith/fileSizeText/lastSeenText/displayName etc.; added
  from Victor's version: Message.isForwarded (+ copyWith), Message.timeText,
  Reaction.isMyReaction, User.isVerified, Conversation.isPinned,
  Conversation.name/unreadCount/isOnline/isVerified/lastMessageText/
  lastMessageTime/lastMessageStatus, static getMockConversations().
  No current field was removed or changed; existing constructor call
  sites (data/conversations.dart, mock_messages.dart, new_chat.dart,
  chat.dart) remain valid.
- `lib/features/chat/controllers/inbox_controller.dart` — wrong
  MediaService stub replaced with Victor's InboxController (singleton
  ChangeNotifier: load/archive/unarchive/mute/pin/markAsRead/delete/
  search/totalUnread over mockConversations()). Repetitive Conversation
  reconstruction factored into one _rebuild helper; public API unchanged
  from Victor's version.
- `lib/features/chat/screens/conversations_screen.dart` — import fix
  only: nonexistent `chat_screen.dart` -> `chat.dart` (ChatScreen).
  Aurora colors kept.
- `lib/features/chat/widgets/contact_card.dart` — import fixes only:
  `call.dart`/`profile.dart` -> `../screens/call.dart` /
  `../screens/profile.dart`. CallScreen(user:, isVideo:) and
  ProfileScreen(user:) signatures verified.
- `lib/features/chat/screens/profile.dart` — stray leading `Enter`
  token removed; otherwise untouched.
- `lib/features/chat/widgets/app_bar.dart` — merged Victor's optional
  subtitle/leading/onTitleTap parameters (chat.dart already passed
  subtitle + leading, which did not compile before); current title
  style and ChatColors kept.

### Deliberately NOT taken from Victor's versions
- screens/widgets/message_bubble.dart: kept the Aurora asymmetric
  bubble rewrite (Phase 1); Victor's iOS-blue bubble with elastic
  scale-in was not restored.
- conversations_screen, conversation_tile, chat_app_bar,
  message_input_bar, message_options_sheet, reply_preview: kept the
  Aurora-token versions (Phase 2); Victor's hardcoded iOS Color(0x...)
  versions were not restored. Their model member references
  (name/unreadCount/lastMessageText/Time/Status/isOnline/isVerified/
  isPinned, ChatMessage/MessageType aliases) are now provided by the
  merged models + chat_models barrel.

### Notes / still unverified
- `lib/features/chat/data/9` junk file (1 byte) still exists; snapshot
  push cannot delete files, so it was left in place locally too.
- Duplicate ConversationTile classes (widgets/tile.dart vs
  screens/widgets/conversation_tile.dart) remain pre-existing.
- No Flutter SDK: flutter analyze/build and runtime behavior of the
  merged chat files are unverified. Read-only checks passed: bracket
  balance on all 8 created/changed files, 0 Color(0x...) in changed
  files, 0 package:setrise in lib/features/chat, all imports in
  changed files resolve.

## Date / News / Live / Studio merge (2026-12-02)

Victor pasted another AI's fix report for date, news, live and studio and the
fixes were merged with Aurora kept (same methodology as the chat merge).
Created the missing dating_profile_model, news_post_model, rize_repost_service,
13 live files (mock data, gift/comment/schedule models, FollowController,
host/voice widgets, game_live_screen), 10 news copies at the paths importers
actually reference (old misnamed files remain — snapshot push cannot delete),
studio filter_registry + upload_settings (adapted to real importer APIs), and
test/features_smoke_test.dart (imports fixed to package:creator_studio).
Applied verified edits: leading-Enter removal (8 files), missing imports,
_buildTopBar(BuildContext), DateTime null fixes, google_maps_flutter removal
(map screens rebuilt as LiveColors card lists), junk-tail trims, mutable model
fields, voice_participant_tile replacement, draft_repository rewritten from
broken drift to JSON-on-disk (decode bug fixed), isMergeable inserted into 13
command classes, entity JSON converters, MediaSource mimeType getter,
sourceById fixes, ffmpeg _colorToHex(Color).
NOT taken: the pasted pre-Aurora studio_colors.dart (Aurora version kept).
Deferred (need analyzer/SDK): Riverpod 3 migration (pubspec pins riverpod
^2.6.1, current APIs valid), package-API edits for gal/record/pro_image_editor/
background_downloader, build_runner generation for studio entities.
Still unverified without a Flutter SDK: analyze/build/test/runtime.

## Comment fix (2026-12-02)

Fixed the comment feature left broken after the merges: two imports pointed
at nonexistent comment_models.dart (now comment_model.dart) and the private
enum _MediaType was used across three files (renamed to CommentMediaType,
15 occurrences). Mechanical rename only; still unverified without an SDK.

## External fix-set merge 3 (2026-12-02)

Victor pasted another AI's "final fixed files" (from a different sandbox
copy) and said apply everything; merged with Aurora kept, verifying each
item against this repo first.
Created lib/features/setrize/models/story_model.dart (was missing;
StoryModel/StoryStatus/mockStories matching stories_bar.dart, ring colors
from AuroraColors.dark tokens, no Color(0x...) literals).
upload_pipeline.dart: adopted background_downloader 9.x sealed update
handling (TaskStatusUpdate vs TaskProgressUpdate, Updates.statusAndProgress,
pause cancels uploads) while keeping fields/fileField/allowCellular and
settings.endpoint/method/maxRetries; public API unchanged.
gallery_save_service.dart: requestPermission() now actually requests access.
Removed leading-Enter corruption in 5 map/music files.
Verified line fixes applied: missing share_data imports (7 files using
ShareData: chat share_message_sheet, comments_screen, share_music_button,
profile_screen, setrize post_card, product_detail_screen,
share_product_button — share_sheet.dart does not re-export ShareData);
drafts_screen const/null savedAt -> fixed DateTime(2026,...) and non-const
constructor; now_playing iconSize moved from Icon to IconButton (x2);
music search_screen SearchController aliased as music (conflicts with
Flutter's); missing closing paren in order_issue/price_alerts/sell_faster
screens; marketplace_screen const Text with interpolation; gift_card_service
mockGiftCardValues -> giftCardAmounts (3x); seller_dashboard missing
order_card import; advanced_cart missing cart_model/product_model imports;
marketplace_listing_detail chat.ChatScreen -> ChatScreen;
face_detection_service non-const FaceDetectorOptions, nullable landmarks
filtered, Point<int> .x/.y; date/blind/speed cards height:infinity ->
BoxConstraints.expand; date_home TabBar wrapped in Expanded;
matches_tab emoji imageUrl shown as text instead of NetworkImage.
NOT taken: pasted pubspec.yaml (name: setrise + all deps "any" would break
this repo's creator_studio package and 38 package:creator_studio imports,
re-add google_maps_flutter, drop google_fonts) and pasted comment_model.dart
(would revert CommentMediaType to MediaType, breaking the comment fix).
Skipped as not real here: app_routes sellerAvatar (no app_routes.dart, no
sellerAvatar routing), profile_screen late-init (fields are literals),
advanced_compare _imageRow (no such code; file holds AffiliateDashboardScreen),
filters_panel label/activeColor (already filter.name + activeColor),
image_editor pro_image_editor 12 migration (repo pins 11.5.2).
Still unverified without a Flutter SDK: analyze/build/test/runtime.

## Rename: Creator Studio -> SetRise (2026-12-02)

User chose the full rename: the app is SetRise only, features unchanged
(including the studio feature; internal Studio* classes, the studio folder
and StudioColors keep their names).

- pubspec.yaml: name creator_studio -> setrise; description updated.
  All pinned dependency versions kept, including google_fonts and
  shared_preferences. Added three deps the code already imported but
  pubspec lacked: google_maps_flutter ^2.6.1, flutter_whisper_kit ^0.2.0,
  audio_analyzer ^0.1.2.
- Imports: package:creator_studio/ -> package:setrise/ in 39 files
  (lib + test); zero remain.
- App label: MaterialApp title, Android android:label, iOS
  CFBundleDisplayName and permission strings -> SetRise;
  CFBundleName -> setrise.
- Gallery album name 'Creator Studio' -> 'SetRise' (export_screen,
  gallery_save_service x2).
- Still unverified without a Flutter SDK: pub get/analyze/build/test.

## Fixed-source merge (2026-12-03)

Victor uploaded setrise3-fixed-source_0_eyq4.zip and explicitly approved
applying and pushing it after the execution-risk warning. Compared with
main d61bb1e1, the ZIP had 64 new files, 81 modified files and 9 malformed
junk files removed. Its AUDIT_REPORT_AR.md claims pub get, build_runner,
18 tests, analyze with no errors (105 warnings / 1,165 infos), and a debug
APK build succeeded in the source environment; Muse did not rerun those
checks locally because this environment has no Flutter SDK.
Merged: Android Gradle scaffold/MainActivity/resources, generated
Freezed/JSON files, missing studio/home/music/news/post files, dependency
and API fixes, record_linux and ffmpeg min shims, pubspec.lock, audit/file
indexes. The Android APK workflow was prepared locally but GitHub rejected
pushing .github/workflows/android-apk.yml with 403 Resource not accessible
by integration, so it is not on main yet. The workflow restores launcher icons from UTF-8 Base64 payloads under
`tool/android_binaries/`, and downloads the official Gradle 9.9.4 Wrapper JAR
at build time with an independently published SHA-256 check. The obsolete
Gradle 2.10 Wrapper JAR was deliberately removed; run
`bash tool/restore_android_binaries.sh` after cloning before invoking Gradle. Generated plugin registrants and
the IDE .iml file from the ZIP were not committed because the repo ignores
them as generated/local files.
