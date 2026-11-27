import 'dart:io';

/// Central app configuration.
///
/// TODO(release): replace the TEST ad unit IDs below with the real AdMob
/// IDs, and set the real AdMob App ID in AndroidManifest.xml /
/// Info.plist. Test IDs are Google's official sample IDs and only ever
/// serve test ads.
class AppConfig {
  static const String appName = 'My Scanar';
  static const String versionLabel = '0.1.0';

  // Google official TEST banner ad unit IDs.
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos =
      'ca-app-pub-3940256099942544/2934735716';

  static String get bannerAdUnitId =>
      Platform.isIOS ? _testBannerIos : _testBannerAndroid;
}
