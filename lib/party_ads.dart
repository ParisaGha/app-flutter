import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'party_store.dart';

class PartyAds {
  PartyAds._();

  static int _finishedRounds = 0;
  static DateTime? _lastShown;
  static InterstitialAd? _ready;
  static bool _loading = false;
  static bool _consentChecked = false;
  static bool _initialized = false;
  static final privacyRequired = ValueNotifier(false);

  static String get _unit => kIsWeb
      ? ''
      : switch (defaultTargetPlatform) {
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
    if (_consentChecked && _finishedRounds % 3 == 0) unawaited(_prepare());
  }

  static Future<void> _prepare() async {
    if (_unit.isEmpty || PartyStore.removesAds || _loading || _ready != null) {
      return;
    }
    _loading = true;
    try {
      final consent = ConsentInformation.instance;
      if (!_consentChecked) {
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
      if (!await consent.canRequestAds() || PartyStore.removesAds) return;
      if (!_initialized) {
        await MobileAds.instance.initialize();
        _initialized = true;
      }
      await InterstitialAd.load(
        adUnitId: _unit,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            if (PartyStore.removesAds) {
              ad.dispose();
            } else {
              _ready = ad;
            }
            _loading = false;
          },
          onAdFailedToLoad: (_) => _loading = false,
        ),
      );
    } catch (_) {
      _loading = false;
    } finally {
      if (!_initialized) _loading = false;
    }
  }

  static Future<void> showBetweenRounds() async {
    if (_finishedRounds == 0 ||
        PartyStore.removesAds ||
        _finishedRounds % 3 != 0) {
      return;
    }
    if (_ready == null) await _prepare();
    final ad = _ready;
    if (ad == null || PartyStore.removesAds) return;
    if (_lastShown != null &&
        DateTime.now().difference(_lastShown!) < const Duration(minutes: 10)) {
      return;
    }
    _ready = null;
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _lastShown = DateTime.now(),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        closed.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        closed.complete();
      },
    );
    try {
      await ad.show();
      await closed.future;
    } catch (_) {
      await ad.dispose();
    }
  }

  static Future<void> privacyOptions() async {
    await _ready?.dispose();
    _ready = null;
    await ConsentForm.showPrivacyOptionsForm((_) {});
  }
}
