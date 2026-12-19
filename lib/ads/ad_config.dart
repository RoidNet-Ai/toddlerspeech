import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to: this app's own record, both
/// app ids and all five units per platform (banner, interstitial, rewarded,
/// native, app-open). The ids were created for this app and transplanted
/// here on 2026-12-18; they are committed rather than passed in at build
/// time. The fleet's silent failure was a build that fell back to Google's
/// test publisher: it looked wired, served nothing and earned nothing.
/// There is no fallback here, and no borrowing another app's record either.
/// [isConfigured] is the one thing the rest of the app reads, and an id that
/// is missing, malformed or Google's test publisher turns ads off.
///
/// Audience: this is a parent-facing app for adults (18+), not a kids or
/// Families app and not child-directed. Ads are non-personalised on both
/// platforms with a PG content ceiling, no ATT prompt and no tracking.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  /// This app's own AdMob app ids. The same values live in
  /// android/gradle.properties (ADMOB_APP_ID_ANDROID) and
  /// ios/Flutter/AdMob.xcconfig (ADMOB_APP_ID) for the native manifests;
  /// all three must stay identical.
  static const String androidAppId = 'ca-app-pub-1953373847953177~4494541408';
  static const String iosAppId = 'ca-app-pub-1953373847953177~8242214727';

  /// This app's own unit ids, one per format per platform.
  static const String androidBannerUnitId =
      'ca-app-pub-1953373847953177/1599262249';
  static const String iosBannerUnitId =
      'ca-app-pub-1953373847953177/4307159948';
  static const String androidInterstitialUnitId =
      'ca-app-pub-1953373847953177/7818708746';
  static const String iosInterstitialUnitId =
      'ca-app-pub-1953373847953177/4247129396';
  static const String androidRewardedUnitId =
      'ca-app-pub-1953373847953177/6933323289';
  static const String iosRewardedUnitId =
      'ca-app-pub-1953373847953177/7024647610';
  static const String androidNativeUnitId =
      'ca-app-pub-1953373847953177/4033853890';
  static const String iosNativeUnitId =
      'ca-app-pub-1953373847953177/1407690550';
  static const String androidAppOpenUnitId =
      'ca-app-pub-1953373847953177/5313954000';
  static const String iosAppOpenUnitId =
      'ca-app-pub-1953373847953177/8106483357';

  /// Ads are non-personalised on BOTH platforms, always: no tracking
  /// permission is asked for, no ATT prompt, and the privacy manifest
  /// declares no tracking. A constant, not a switch, so no code path can
  /// turn personalised ads back on.
  static const bool nonPersonalized = true;

  /// Capture builds only: the store set is photographed on a device, and a
  /// live ad is not part of the app a buyer is looking at. The screenshot job
  /// passes --dart-define=CAPTURE_MODE=true; every other build leaves ads on.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => isIos ? iosAppId : androidAppId;

  /// Proof builds (ADMOB_PROOF=true) serve Google's public test units so the
  /// Ads serve check can prove the ad path end to end: SDK ready, request made,
  /// creative drawn. A release build cannot take this path - both values are
  /// compile-time constants - so this is not an unused branch, it is compiled out.
  static const bool proofMode =
      bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;

  static const String _proofBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _proofBannerIos =
      'ca-app-pub-3940256099942544/2934735716';

  static String get bannerUnitId => proofMode
      ? (isIos ? _proofBannerIos : _proofBannerAndroid)
      : (isIos ? iosBannerUnitId : androidBannerUnitId);

  static String get rewardedUnitId =>
      isIos ? iosRewardedUnitId : androidRewardedUnitId;

  static String get interstitialUnitId =>
      isIos ? iosInterstitialUnitId : androidInterstitialUnitId;

  static String get appOpenUnitId =>
      isIos ? iosAppOpenUnitId : androidAppOpenUnitId;

  static String get nativeUnitId =>
      isIos ? iosNativeUnitId : androidNativeUnitId;

  /// Capture-harness override: the golden run pins ads off so the frames are
  /// deterministic and do not depend on whether an AdMob record exists. Only
  /// test/capture_test.dart sets this; the app never does, so runtime behaviour
  /// is unchanged.
  @visibleForTesting
  static bool forceAdsOff = false;

  /// True only when every identifier this app uses is a real one.
  static bool get isConfigured =>
      !captureMode &&
      !forceAdsOff &&
      isReal(androidAppId) &&
      isReal(iosAppId) &&
      isReal(androidBannerUnitId) &&
      isReal(iosBannerUnitId) &&
      isReal(androidRewardedUnitId) &&
      isReal(iosRewardedUnitId) &&
      isReal(androidInterstitialUnitId) &&
      isReal(iosInterstitialUnitId) &&
      isReal(androidNativeUnitId) &&
      isReal(iosNativeUnitId) &&
      isReal(androidAppOpenUnitId) &&
      isReal(iosAppOpenUnitId);

  static final RegExp _shape = RegExp(r'^ca-app-pub-\d{16}[~/]\d+$');

  /// A real AdMob id: the publisher and unit shape, and not the test publisher.
  static bool isReal(String id) =>
      _shape.hasMatch(id) && (proofMode || !id.startsWith(testPublisher));
}
