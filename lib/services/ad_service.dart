import 'package:google_mobile_ads/google_mobile_ads.dart';

enum AdScreen {
  studentDashboard,
  teacherDashboard,
  studentProfile,
  studentFeedback,
  notifications,
}
  
class AdService {
  AdService._();

  static final Map<AdScreen, BannerAd?> _ads = {};
  static final Map<AdScreen, bool> _loaded = {};

  // ─── Ad Sizes ────────────────────────────────────────────────
  static AdSize _sizeFor(AdScreen screen) {
    switch (screen) {
      case AdScreen.teacherDashboard:
        return AdSize.fullBanner;
      case AdScreen.studentProfile:
        return AdSize.largeBanner;
      case AdScreen.studentFeedback:
        return AdSize.mediumRectangle;
      case AdScreen.notifications:
      case AdScreen.studentDashboard:
      default:
        return AdSize.banner;
    }
  }

  // ─── Ad Unit IDs ─────────────────────────────────────────────
  static String _unitIdFor(AdScreen screen) {
    switch (screen) {
      case AdScreen.teacherDashboard:
        return 'ca-app-pub-3940256099942544/6300978111';
      case AdScreen.studentProfile:
        return 'ca-app-pub-3940256099942544/6300978111';
      case AdScreen.studentFeedback:
        return 'ca-app-pub-3940256099942544/6300978111';
      case AdScreen.notifications:
        return 'ca-app-pub-3940256099942544/6300978111';
      case AdScreen.studentDashboard:
      default:
        return 'ca-app-pub-3940256099942544/6300978111';
    }
  }

  // ─── Load ────────────────────────────────────────────────────
  static void loadBanner({
    required AdScreen screen,
    required Function() onLoaded,
  }) {
    _ads[screen]?.dispose();
    _ads[screen] = null;
    _loaded[screen] = false;

    final ad = BannerAd(
      size: _sizeFor(screen),
      adUnitId: _unitIdFor(screen),
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          _loaded[screen] = true;
          onLoaded();
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          _ads[screen] = null;
          _loaded[screen] = false;
        },
      ),
    );

    ad.load();
    _ads[screen] = ad;
  }

  // ─── Getters ─────────────────────────────────────────────────
  static BannerAd? bannerAdFor(AdScreen screen) => _ads[screen];

  static bool isLoadedFor(AdScreen screen) => _loaded[screen] ?? false;

  // ─── Dispose ─────────────────────────────────────────────────
  static void disposeBanner(AdScreen screen) {
    _ads[screen]?.dispose();
    _ads[screen] = null;
    _loaded[screen] = false;
  }

  static void disposeAll() {
    for (final screen in AdScreen.values) {
      _ads[screen]?.dispose();
      _ads[screen] = null;
      _loaded[screen] = false;
    }
  }
}