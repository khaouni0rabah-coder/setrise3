/// Tencent license values, injected at build time. Never hard-code them here.
///
///   flutter build apk \
///     --dart-define=TENCENT_LICENSE_URL=<license url from the Tencent console> \
///     --dart-define=TENCENT_LICENSE_KEY=<license key from the Tencent console>
///
/// Note: values passed with --dart-define are compiled into the app, which is
/// how Tencent's client SDK expects its license to be supplied.
class TencentLicenseConfig {
  const TencentLicenseConfig._();

  static const String licenseUrl = String.fromEnvironment('TENCENT_LICENSE_URL');
  static const String licenseKey = String.fromEnvironment('TENCENT_LICENSE_KEY');

  static bool get isConfigured => licenseUrl.isNotEmpty && licenseKey.isNotEmpty;
}
