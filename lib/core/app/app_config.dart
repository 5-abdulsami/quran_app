/// Publisher details shown in the app. Each link is hidden while its value
/// is empty, so an unset value never ships as a broken link.
abstract final class AppConfig {
  /// The public privacy policy page (required by Google Play).
  static const String privacyPolicyUrl =
      'https://5-abdulsami.github.io/samionyx-privacy/quran-app.html';

  /// Where "Report a problem" sends its email.
  static const String supportEmail = '5abdulsami2004@gmail.com';
}
