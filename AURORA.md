# Aurora UI v4.0 — Applied to SetRise 3 (`setrise3`)

Design-system spec: `aurora-ui-v4-consolidated-en__1__0_8uku.pdf`
(Aurora UI v4.0 Consolidated — SetRize · Minimal • Premium • Social • Smooth).
Applied 2026-12-01. Aurora is now the single source of truth for colors,
type, motion, radius, elevation and state layers in this repo.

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
| `app_colors.dart` | 1, 7 | `AuroraColors.dark` / `.light` token sets (silver primary, purple removed), `surfaceTone()` helper, state-layer opacities |
| `app_text_styles.dart` | 2 | All 11 roles in Inter via `google_fonts` (displayLarge … priceStrike) + `textTheme()` |
| `app_spacing.dart` | 6.3, 18 | 8pt grid: space4/8/12/16/24/32/48 + dense 16 / airy 24 |
| `app_radius.dart` | 6.4, 8, 18 | radiusCard 22, radiusCardLarge 24, radiusShop 18, radiusPill 999, `stadiumRadius(height) => height / 2`, squircle via `ContinuousRectangleBorder` |
| `app_motion.dart` | 3.1, 3.3 | micro 150 / standard 220 / emphasized 320 / bouncy 550ms, passive mount 250ms, image crossfade 200ms, 600ms spring ceiling + `AuroraSpringTimeout` |
| `app_physics.dart` | 3.2 | `CustomSnapPhysics` (mass 1, stiffness 180, damping 22; fling > 300 px/s), dating-swipe + archive thresholds, `AuroraBouncingScrollPhysics` |
| `app_effects.dart` | 5, 6, 7, 15.3–15.5 | Content-adaptive color engine (local dart:ui extraction in `compute()`, HSL clamp L 10–18% / S ≤ 45%, cache, fallback gradient), elevation0/1/2, hairline cards, glass scope (3 surfaces only), tonal elevation, state layers, skeleton shimmer, haptics |
| `app_icons.dart` | 4, 15.1 | 2px stroke, sizes 24 / 26 nav / 18 small / 22 list-row, 44px min touch target, `AuroraIcon` filled-active helper |
| `gallery_widget.dart` | 10 | One reusable Gallery: BouncingScrollPhysics + spring settle, dots (6px/6px gap), "n / m" counter pill beyond 6 images, aspect lock, zoom resets on swipe, shop thumbnail strip, chat 240px cap |
| `message_bubble.dart` | 12 | Asymmetric Claude-style bubbles (own = surfaceVariant + 10% primary tint, other = no bubble), 18px/4px radii, 78% max width, grouping (4px/16px), `AuroraTypingIndicator`, "Seen" caption |
| `sectioned_list_row.dart` | 13 | `SectionedListRow` (56px, 22px icon, 8% pressed overlay), `SectionedListHeader`, `SectionedListSection` |
| `app_theme.dart` | 1, 7, 8, 13.4, 15.5 | `AuroraTheme.dark()` / `.light()` (separate constants), `auroraThemeModeProvider` (Dark/Light/System, SharedPreferences key `aurora_theme_mode`, default System), Stadium buttons, 1.5px input borders + 10% focus ring |
| `aurora.dart` | 18 | Barrel export for the whole system |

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
