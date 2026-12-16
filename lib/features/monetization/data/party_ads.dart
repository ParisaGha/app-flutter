import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:prove_it/features/monetization/data/party_store.dart';

/// Facade over Google Mobile Ads and the consent form (UMP).
///
/// Shows at most one interstitial after every third finished round and never
/// within ten minutes of the last one. Plus or ad-free users see no ads.
class PartyAds {
  PartyAds._();

  static int _finishedRounds = 0;
  static DateTime? _lastShown;
  static InterstitialAd? _ready;
  static Future<void>? _pendingLoad;
  static bool _consentChecked = false;
  static bool _initialized = false;
  static const _useTestAds =
      kDebugMode && bool.fromEnvironment('ADMOB_TEST_ADS');
  static final privacyRequired = ValueNotifier(false);

  static String get _unit => kIsWeb
      ? ''
      : switch (defaultTargetPlatform) {
          TargetPlatform.android when _useTestAds =>
            'ca-app-pub-3940256099942544/1033173712',
          TargetPlatform.iOS when _useTestAds =>
            'ca-app-pub-3940256099942544/4411468910',
          TargetPlatform.android => const String.fromEnvironment(
            'ADMOB_ANDROID_INTERSTITIAL',
          ),
          TargetPlatform.iOS => const String.fromEnvironment(
            'ADMOB_IOS_INTERSTITIAL',
          ),
          _ => '',
        };

  static void completedRound() {
    _finishedRounds++;
    // Test ads also reload after the third round, so a failed early load is
    // retried before the ad is due. [_prepare] skips an ad that is ready.
    if ((_useTestAds && _finishedRounds == 1) ||
        ((_useTestAds || _consentChecked) && _finishedRounds % 3 == 0)) {
      unawaited(_prepare());
    }
  }

  static Future<void> _prepare() {
    if (_unit.isEmpty || PartyStore.removesAds || _ready != null) {
      return Future.value();
    }
    return _pendingLoad ??= _loadAd().whenComplete(() => _pendingLoad = null);
  }

  static Future<void> _loadAd() async {
    try {
      final consent = ConsentInformation.instance;
      if (!_useTestAds && !_consentChecked) {
        final updated = Completer<bool>();
        consent.requestConsentInfoUpdate(
          ConsentRequestParameters(),
          () => updated.complete(true),
          (_) => updated.complete(false),
        );
        if (!await updated.future.timeout(
          const Duration(seconds: 4),
          onTimeout: () => false,
        )) {
          return;
        }
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        privacyRequired.value =
            await consent.getPrivacyOptionsRequirementStatus() ==
            PrivacyOptionsRequirementStatus.required;
        _consentChecked = true;
      }
      if ((!_useTestAds && !await consent.canRequestAds()) ||
          PartyStore.removesAds) {
        return;
      }
      if (!_initialized) {
        await MobileAds.instance.initialize();
        _initialized = true;
      }
      final loaded = Completer<InterstitialAd?>();
      await InterstitialAd.load(
        adUnitId: _unit,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            if (loaded.isCompleted) {
              ad.dispose();
            } else {
              loaded.complete(ad);
            }
          },
          onAdFailedToLoad: (_) {
            if (!loaded.isCompleted) loaded.complete(null);
          },
        ),
      );
      final ad = await loaded.future.timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          loaded.complete(null);
          return null;
        },
      );
      if (PartyStore.removesAds) {
        await ad?.dispose();
      } else {
        _ready = ad;
      }
    } catch (_) {
      // Ads are optional, so loading failures never interrupt a game.
    }
  }

  static bool get testPreviewEnabled => _useTestAds && _unit.isNotEmpty;

  static Future<bool> showTestPreview() async {
    if (!testPreviewEnabled || PartyStore.removesAds) return false;
    await _prepare();
    return _showReadyAd();
  }

  static Future<void> showBetweenRounds() async {
    if (_finishedRounds == 0 ||
        PartyStore.removesAds ||
        _finishedRounds % 3 != 0) {
      return;
    }
    if (_ready == null) {
      final preparation = _prepare();
      if (_useTestAds || _consentChecked) {
        await preparation.timeout(const Duration(seconds: 2), onTimeout: () {});
      } else {
        await preparation;
      }
    }
    if (_lastShown != null &&
        DateTime.now().difference(_lastShown!) < const Duration(minutes: 10)) {
      return;
    }
    await _showReadyAd();
  }

  static Future<bool> _showReadyAd() async {
    final ad = _ready;
    if (ad == null || PartyStore.removesAds) return false;
    _ready = null;
    final closed = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _lastShown = DateTime.now(),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        closed.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        closed.complete(false);
      },
    );
    try {
      await ad.show();
      return await closed.future;
    } catch (_) {
      await ad.dispose();
      return false;
    }
  }

  static Future<void> privacyOptions() async {
    await _ready?.dispose();
    _ready = null;
    await ConsentForm.showPrivacyOptionsForm((_) {});
  }
}
