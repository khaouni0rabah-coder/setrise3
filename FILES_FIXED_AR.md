# فهرس الملفات التي أُصلحت أو أُنشئت في SetRise

جُمعت القائمة من تغييرات Git الحالية بتاريخ 2026-12-03. العدد: **150 إدخالًا**، ويشمل ملف الفهرس نفسه. الملفات المؤقتة تحت `ios/Flutter/ephemeral/` لم تُدرج لأنها مخرجات محلية أنشأها Flutter وليست ملفات إصلاح للمستودع. حالة كل ملف موضحة بين قوسين.

## إعدادات المشروع والاعتماديات والتوثيق

- `.github/workflows/android-apk.yml` — مضاف/أُنشئ.
- `.gitignore` — مضاف/أُنشئ.
- `AUDIT_REPORT_AR.md` — مضاف/أُنشئ.
- `FILES_FIXED_AR.md` — فهرس التغييرات الحالي.
- `pubspec.lock` — مضاف/أُنشئ.
- `pubspec.yaml` — مُعدّل.
- `third_party/ffmpeg_kit_flutter_new_min_shim/lib/ffmpeg_kit.dart` — مضاف/أُنشئ؛ يوجّه استيراد Whisper إلى FFmpeg الكامل.
- `third_party/ffmpeg_kit_flutter_new_min_shim/lib/ffmpeg_session.dart` — مضاف/أُنشئ.
- `third_party/ffmpeg_kit_flutter_new_min_shim/lib/return_code.dart` — مضاف/أُنشئ.
- `third_party/ffmpeg_kit_flutter_new_min_shim/pubspec.yaml` — مضاف/أُنشئ.

## معالجة عدم توافق record_linux مع واجهة التسجيل

- `third_party/record_linux/CHANGELOG.md` — مضاف/أُنشئ؛ توثيق الحزمة الأصلية 1.1.1.
- `third_party/record_linux/LICENSE` — مضاف/أُنشئ؛ ترخيص الحزمة.
- `third_party/record_linux/README.md` — مضاف/أُنشئ.
- `third_party/record_linux/analysis_options.yaml` — مضاف/أُنشئ.
- `third_party/record_linux/example/README.md` — مضاف/أُنشئ.
- `third_party/record_linux/lib/record_linux.dart` — مضاف/أُنشئ مع توافق `hasPermission(request:)`.
- `third_party/record_linux/linux/CMakeLists.txt` — مضاف/أُنشئ.
- `third_party/record_linux/linux/include/record_linux/record_linux_plugin.h` — مضاف/أُنشئ؛ ترويسة الإضافة الأصلية.
- `third_party/record_linux/linux/record_linux_plugin.cc` — مضاف/أُنشئ.
- `third_party/record_linux/pubspec.yaml` — مضاف/أُنشئ.

## منصة Android وملفات Flutter للمنصات

- `android/.gitignore` — مضاف/أُنشئ.
- `android/app/build.gradle.kts` — مضاف/أُنشئ.
- `android/app/src/debug/AndroidManifest.xml` — مضاف/أُنشئ.
- `android/app/src/main/AndroidManifest.xml` — مُعدّل.
- `android/app/src/main/kotlin/app/setrise/setrise/MainActivity.kt` — مضاف/أُنشئ.
- `android/app/src/main/res/drawable-v21/launch_background.xml` — مضاف/أُنشئ.
- `android/app/src/main/res/drawable/launch_background.xml` — مضاف/أُنشئ.
- `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` — مضاف/أُنشئ.
- `android/app/src/main/res/mipmap-mdpi/ic_launcher.png` — مضاف/أُنشئ.
- `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png` — مضاف/أُنشئ.
- `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` — مضاف/أُنشئ.
- `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` — مضاف/أُنشئ.
- `android/app/src/main/res/values-night/styles.xml` — مضاف/أُنشئ.
- `android/app/src/main/res/values/styles.xml` — مضاف/أُنشئ.
- `android/app/src/profile/AndroidManifest.xml` — مضاف/أُنشئ.
- `android/build.gradle.kts` — مضاف/أُنشئ.
- `android/go` — محذوف/اسم تالف أزيل.
- `android/gradle.properties` — مضاف/أُنشئ.
- `android/gradle/wrapper/gradle-wrapper.jar` — موجود وأُخرج من التجاهل؛ أصبح قابلًا للإضافة إلى Git/CI.
- `android/gradlew` — موجود وأُخرج من التجاهل؛ أصبح قابلًا للإضافة إلى Git/CI.
- `android/gradlew.bat` — موجود وأُخرج من التجاهل؛ أصبح قابلًا للإضافة إلى Git/CI.
- `android/gradle/wrapper/gradle-wrapper.properties` — مضاف/أُنشئ.
- `android/settings.gradle.kts` — مضاف/أُنشئ.

## core ونقطة دخول التطبيق

- `core/lib/network.dart` — مُعدّل؛ تكييف فحص الاتصال مع قائمة النتائج في `connectivity_plus 6.1.5`.
- `core/pubspec.yaml` — مُعدّل؛ تحديث اعتماد `connectivity_plus` وحدود SDK المطلوبة.
- `lib/core/theme/app_theme.dart` — مُعدّل.
- `lib/core/widgets/person_card.dart` — مُعدّل.
- `lib/main.dart` — مُعدّل.

## ملفات أخرى

- `ios/ggg` — محذوف/اسم تالف أزيل.
- `web/f` — محذوف/اسم تالف أزيل.

## ميزة chat

- `lib/features/chat/screens/advanced_search.dart` — مُعدّل.
- `lib/features/chat/screens/backup_screen.dart` — مُعدّل.
- `lib/features/chat/screens/chat.dart` — مُعدّل.
- `lib/features/chat/screens/chat_lock.dart` — مُعدّل.
- `lib/features/chat/screens/search.dart` — مُعدّل.
- `lib/features/chat/screens/widgets/conversation_tile.dart` — مُعدّل.
- `lib/features/chat/screens/widgets/message_options_sheet.dart` — مُعدّل.
- `lib/features/chat/theme/colors.dart` — مُعدّل.

## ميزة comment

- `lib/features/comment/theme/app_colors.dart` — مُعدّل.

## ميزة date

- `lib/features/date/screens/date_home_screen.dart` — مُعدّل.
- `lib/features/date/screens/tabs/discover_tab.dart` — مُعدّل.
- `lib/features/date/screens/tabs/matches_tab.dart` — مُعدّل.
- `lib/features/date/screens/widgets/action_buttons.dart` — مُعدّل.
- `lib/features/date/screens/widgets/match_overlay.dart` — مُعدّل.
- `lib/features/date/screens/widgets/swipe_card.dart` — مُعدّل.
- `lib/features/date/theme/app_colors.dart` — مُعدّل.

## ميزة home

- `lib/features/home/screens/main_screen.dart` — مُعدّل.
- `lib/features/home/screens/widgets/filter_sheet.dart` — مضاف/أُنشئ.
- `lib/features/home/screens/widgets/top_bar.dart` — مُعدّل.
- `lib/features/home/theme/app_colors.dart` — مضاف/أُنشئ.

## ميزة live

- `lib/features/live/models/vip_system_model.dart` — مُعدّل.
- `lib/features/live/screens/live_audio_room_screen.dart` — مُعدّل.
- `lib/features/live/screens/stream_settings_screen.da` — محذوف/اسم تالف أزيل.
- `lib/features/live/screens/stream_settings_screen.dart` — مُعدّل.
- `lib/features/live/theme/app_colors.dart` — مُعدّل.
- `lib/features/live/widgets/full_host_control_panel.dart` — مُعدّل.

## ميزة map

- `lib/features/map/theme/app_colors.dart` — مُعدّل.

## ميزة music

- `lib/features/music/controllers/library_controller.dart` — مُعدّل.
- `lib/features/music/screens/library_screen.dart` — مُعدّل.
- `lib/features/music/services/library_service.dart` — مُعدّل.
- `lib/features/music/theme/app_colors.dart` — مُعدّل.
- `lib/features/music/widgets/now_playing_swipe.dart` — مضاف/أُنشئ.

## ميزة news

- `lib/features/news/controllers/rize_reply_controller` — محذوف/اسم تالف أزيل.
- `lib/features/news/controllers/rize_reply_controller.dart` — مضاف/أُنشئ.
- `lib/features/news/screens/following_feed_screen` — محذوف/اسم تالف أزيل.
- `lib/features/news/screens/following_feed_screen.dart` — مضاف/أُنشئ.
- `lib/features/news/screens/widgets/news_post_card.dart` — مُعدّل.
- `lib/features/news/theme/app_colors.dart` — مُعدّل.
- `lib/features/news/widgets/rize_quote_card. dar` — محذوف/اسم تالف أزيل.

## ميزة post

- `lib/features/post/data/templates_data.dart` — مُعدّل.
- `lib/features/post/screens/gallery_screen.dart` — مُعدّل.
- `lib/features/post/screens/text_rize_screen.com` — محذوف/اسم تالف أزيل.
- `lib/features/post/screens/text_rize_screen.dart` — مضاف/أُنشئ.
- `lib/features/post/theme/app_colors.dart` — مُعدّل.

## ميزة profile

- `lib/features/profile/screens/profile_screen.dart` — مُعدّل.
- `lib/features/profile/theme/app_colors.dart` — مُعدّل.
- `lib/features/profile/theme/app_text_styles.dart` — مُعدّل.

## ميزة setrize

- `lib/features/setrize/models/post_model.dart` — مُعدّل.
- `lib/features/setrize/models/story_model.dart` — مُعدّل.
- `lib/features/setrize/screens/post_card.dart` — مُعدّل.
- `lib/features/setrize/screens/widgets/top_bar.dart` — مُعدّل.
- `lib/features/setrize/theme/app_colors.dart` — مُعدّل.
- `lib/features/setrize/theme/app_text_styles.dart` — مُعدّل.

## ميزة settings

- `lib/features/settings/theme/app_colors.dart` — مُعدّل.

## ميزة shar

- `lib/features/shar/models/share_data.dart` — مُعدّل.
- `lib/features/shar/screens/share_sheet.dart` — مُعدّل.
- `lib/features/shar/screens/widgets/share_sheet.dart` — مُعدّل.
- `lib/features/shar/screens/widgets/t` — محذوف/اسم تالف أزيل.
- `lib/features/shar/theme/app_colors.dart` — مُعدّل.

## ميزة shop

- `lib/features/shop/models/shop_models.dart` — مُعدّل.
- `lib/features/shop/screens/product_detail_screen.dart` — مُعدّل.
- `lib/features/shop/theme/app_colors.dart` — مُعدّل.
- `lib/features/shop/widgets/product_card.dart` — مُعدّل.

## ميزة studio

- `lib/features/studio/ai/background_removal_service.dart` — مُعدّل.
- `lib/features/studio/ai/smart_cut_service.dart` — مُعدّل.
- `lib/features/studio/ai/whisper_transcription_service.dart` — مُعدّل.
- `lib/features/studio/audio/audio_playback_service.dart` — مُعدّل.
- `lib/features/studio/composition/composition_engine.dart` — مُعدّل.
- `lib/features/studio/entities/layer.dart` — مُعدّل.
- `lib/features/studio/entities/layer.freezed.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/layer.g.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/media_source.freezed.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/media_source.g.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/project.dart` — مُعدّل.
- `lib/features/studio/entities/project.freezed.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/project.g.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/track.dart` — مُعدّل.
- `lib/features/studio/entities/track.freezed.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/track.g.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/transform.dart` — مُعدّل.
- `lib/features/studio/entities/transform.freezed.dart` — مضاف/أُنشئ.
- `lib/features/studio/entities/transform.g.dart` — مضاف/أُنشئ.
- `lib/features/studio/export/export_settings.dart` — مُعدّل.
- `lib/features/studio/export/export_settings.freezed.dart` — مضاف/أُنشئ.
- `lib/features/studio/export/export_settings.g.dart` — مضاف/أُنشئ.
- `lib/features/studio/export/video_compression_service.dart` — مُعدّل.
- `lib/features/studio/providers/studio_providers.dart` — مضاف/أُنشئ.
- `lib/features/studio/recording/camera_recorder_service.dart` — مُعدّل.
- `lib/features/studio/recording/media_picker_service.dart` — مُعدّل.
- `lib/features/studio/render/adapters/easy_video_editor_adapter.dart` — مُعدّل.
- `lib/features/studio/render/adapters/ffmpeg_render_adapter.dart` — مُعدّل.
- `lib/features/studio/screens/auto_captions_screen.dart` — مُعدّل.
- `lib/features/studio/screens/camera_screen.dart` — مُعدّل.
- `lib/features/studio/screens/image_editor_screen.dart` — مُعدّل.
- `lib/features/studio/state/pending_import.dart` — مضاف/أُنشئ.
- `lib/features/studio/theme/studio_colors.dart` — مُعدّل.
- `lib/features/studio/uploads/upload_pipeline.dart` — مُعدّل.
- `lib/features/studio/widgets/filters_panel.dart` — مُعدّل.

## ميزة user

- `lib/features/user/screens/user_preview_sheet.dart` — مُعدّل.
- `lib/features/user/screens/widgets/user_preview_sheet.dart` — مُعدّل.

## ملاحظة حول الملفات المعاد تسميتها

أُزيلت أسماء Dart المبتورة أو المشوهة، وأضيفت النسخ الصحيحة بامتداد `.dart` عند وجود محتوى صالح. لا يتضمن هذا الفهرس الملفات المؤقتة الناتجة عن البناء، ولا يعني أن التغييرات رُفعت إلى GitHub؛ بقيت محلية في مساحة العمل.
