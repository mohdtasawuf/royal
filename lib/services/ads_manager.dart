
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsManager {
  static final AdsManager _instance = AdsManager._internal();
  factory AdsManager() => _instance;
  AdsManager._internal();

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isBannerLoaded = false;

  // USER PROVIDED ID for Banner (Android)
  // Note: iOS ID not provided, using Test ID.
  final String _androidBannerId = 'ca-app-pub-8511415533204026/4987163717';
  final String _iosBannerId = 'ca-app-pub-3940256099942544/2934735716'; // Test ID

  // Test ID for Interstitial (User didn't provide specific Interstitial ID)
  final String _androidInterstitialId = 'ca-app-pub-3940256099942544/1033173712'; 
  final String _iosInterstitialId = 'ca-app-pub-3940256099942544/4411468910';

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    _loadBanner();
    _loadInterstitial();
  }

  void _loadBanner() {
    _bannerAd = BannerAd(
      adUnitId: Platform.isAndroid ? _androidBannerId : _iosBannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          _isBannerLoaded = true;
          debugPrint('Banner Ad Loaded');
        },
        onAdFailedToLoad: (ad, error) {
          _isBannerLoaded = false;
          ad.dispose();
          debugPrint('Banner Ad Failed: $error');
        },
      ),
    )..load();
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: Platform.isAndroid ? _androidInterstitialId : _iosInterstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          debugPrint('Interstitial Ad Loaded');
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial Ad Failed: $error');
        },
      ),
    );
  }

  Widget getBannerWidget() {
    if (_isBannerLoaded && _bannerAd != null) {
      return SizedBox(
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> showInterstitial() async {
    final completer = Completer<void>();
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadInterstitial(); // Reload for next time
          if (!completer.isCompleted) completer.complete();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _loadInterstitial();
          if (!completer.isCompleted) completer.complete();
        },
      );
      _interstitialAd!.show();
      _interstitialAd = null;
    } else {
      _loadInterstitial();
      completer.complete();
    }
    await completer.future;
  }

  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
  }
}
