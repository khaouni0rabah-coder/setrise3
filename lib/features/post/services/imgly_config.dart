import 'package:imgly_editor/imgly_editor.dart';

/// IMG.LY settings. The license key is NEVER stored in the repo: it is passed
/// at build time with --dart-define=IMGLY_LICENSE=... (Codemagic secure
/// variable). Without it the SDK runs in evaluation mode (watermark).
class ImglyConfig {
  ImglyConfig._();

  static const String _license = String.fromEnvironment('IMGLY_LICENSE');

  static EditorSettings settings() =>
      EditorSettings(license: _license.isEmpty ? null : _license);
}
