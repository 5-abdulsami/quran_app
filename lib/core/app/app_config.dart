/// Publisher details shown in the app. Each link is hidden while its value
/// is empty, so an unset value never ships as a broken link.
abstract final class AppConfig {
  /// The public privacy policy page (required by Google Play).
  static const String privacyPolicyUrl =
      'https://5-abdulsami.github.io/samionyx-privacy/quran-app.html';

  /// Where "Report a problem" sends its email.
  static const String supportEmail = '5abdulsami2004@gmail.com';

  /// Where the hadith collections are downloaded from: the assets of the
  /// app's GitHub release [hadithPacksRelease] (built by
  /// tool/build_hadith_packs.dart). A new pack goes in a new release, so a
  /// file the app already knows never changes.
  static const String hadithPacksRelease = 'hadith-data-v1';
  static const String hadithPacksBaseUrl =
      'https://github.com/5-abdulsami/quran_app/releases/download/'
      '$hadithPacksRelease';

  /// Where the smart search pack is downloaded from: the assets of the
  /// app's GitHub release [smartSearchRelease] (built by
  /// tool/semantic/build_semantic_pack.py).
  static const String smartSearchRelease = 'smart-search-v1';
  static const String smartSearchBaseUrl =
      'https://github.com/5-abdulsami/quran_app/releases/download/'
      '$smartSearchRelease';
}
