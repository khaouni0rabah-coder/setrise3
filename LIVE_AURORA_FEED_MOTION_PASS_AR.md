# SetRise 3 — Live Feed / Aurora Motion Pass

## Baseline

- Input package: `setrise3-rize-feed-aurora-pass.zip`
- Repository baseline recorded in the package: commit `4774dc10bd1d0c09dcdf225051d5c14659b08ba6`
- Scope: Live discovery shell, the first-level Live tabs, live-room preview cards, and swipe-card interaction.
- Live Chat and the live-room message stream were not changed.

## Changes implemented

### Aurora Light / Dark

The following surfaces now resolve semantic colors from `AuroraColors.ofContext(context)` instead of fixed `LiveColors` constants:

- `LiveMainTabScreen`
- `LiveFeedScreen`
- `SwipeCard`
- `LiveRoomPreview`
- `GameLiveScreen`
- `AudioRoomsFeedScreen`
- `FollowingStreamersScreen`
- `AiRecommendationsScreen`

Selected tab uses Aurora Violet. Interactive links and focus use Cyan. Live status uses the Aurora success-to-info gradient. Text and separators use the active theme tokens.

### Confirmed Live Feed interaction defects fixed

1. **Incorrect Stack paint order:** the front card was generated first and painted behind later children, while `isTop` was assigned to that obscured card. The visible card could therefore differ from the card that accepted swipe gestures. Paint order is now reversed so index zero is the topmost and interactive card.
2. **Hidden-card tap handling:** cards behind the top card could still expose an `onTap`. Only the front card now responds to tap or swipe gestures.
3. **Swipe feedback:** a completed swipe now animates the card out using `AuroraMotion.standard` and its standard curve before advancing. A short drag animates back to rest. A cancelled gesture also returns to rest.
4. **Reduced motion:** when `MediaQuery.disableAnimations` is enabled, the card advances without the exit or snap-back animation.
5. **Repeated room identity:** a generation key is incremented on every advance so a randomly repeated room cannot retain the previous card's off-screen transform/state.
6. **FollowController lifecycle:** the controller owned by `LiveMainTabScreen` is disposed with the screen.

### First-level Live tabs

- Main Live tabs now use Aurora surfaces, selected state, typography and clean icon buttons with a 48px target.
- Game and Audio Rooms cards now have Aurora surfaces/borders and Material ink feedback.
- The Following list uses a true join action: when the host has a matching live room, `انضم` navigates to that room. Offline entries display a passive offline state rather than an icon that looks like a non-working notification control.
- Recommendation cards and their parent screen follow the active Aurora theme.

### Tests added / extended

- Added `test/features/live/widgets/swipe_card_test.dart` for front-card swipe behavior and non-interactive background cards.
- Extended `test/features_smoke_test.dart` to include `LiveMainTabScreen`, `AudioRoomsFeedScreen`, and `AiRecommendationsScreen`.

## Important remaining limitations

- Live room data is still seeded from `mock_live_rooms.dart` / `mock_audio_rooms.dart`; no production Live API migration was performed.
- `LiveRoomModel` currently exposes `thumbnailEmoji`, not a thumbnail URL or stream URL. The preview therefore retains the emoji fallback; real video thumbnails/stream playback need a backend/media contract.
- Left and right swipes currently both advance to the next room. The overlay now says `التالي` and does not falsely claim to Like or Follow; an actual Follow/Like action needs its own product behavior and state contract.
- The immersive `LiveRoomScreen` and other deep Live tools still have legacy `LiveColors` usage. This pass does not claim the entire Live module has completed Light-theme migration.
- AI recommendations remain a local filter over mock live rooms; they are not backed by an AI recommendation service in this screen.

## Validation performed

- Static source scan passed for delimiter balance and relative-import existence across all 10 changed Dart files.
- Verified changed Live entry/list files no longer reference fixed `LiveColors` directly.
- ZIP integrity check passed.
- `flutter analyze`, `flutter test`, and APK build were **not run**: Flutter and Dart SDKs are not available in this execution environment. Added tests are source changes only; they are not reported as executed.
