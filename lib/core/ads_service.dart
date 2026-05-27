import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:yandex_mobileads/mobile_ads.dart';

class AdsService {
  static bool _isInitialized = false;
  static InterstitialAd? _interstitialAd;
  static bool _isLoading = false;


  static DateTime? _lastAdShownTime;


  static String get _interstitialAdUnitId {
    if (kDebugMode) {

      return Platform.isAndroid ? 'demo-interstitial-yandex' : 'demo-interstitial-yandex';
    }

    return Platform.isAndroid ? 'R-M-19335892-1' : 'R-I-XXXXXX-X';
  }


  static Future<void> init() async {
    if (_isInitialized) return;
    try {

      await YandexAds.initialize();
      _isInitialized = true;
      debugPrint('РСЯ: SDK успешно инициализирован');


      _loadInterstitial();
    } catch (e) {
      debugPrint('РСЯ: Ошибка инициализации SDK: $e');
    }
  }


  static Future<void> _loadInterstitial() async {
    if (_isLoading || _interstitialAd != null) return;
    _isLoading = true;
    try {
      final adLoader = InterstitialAdLoader();
      final adRequest = AdRequest(adUnitId: _interstitialAdUnitId);


      final ad = await adLoader.loadAd(adRequest: adRequest);
      _interstitialAd = ad;
      _isLoading = false;
      debugPrint('РСЯ: Рекламный баннер успешно кэширован и готов к показу');


      _interstitialAd?.setAdEventListener(
        eventListener: InterstitialAdEventListener(
          onAdShown: () {
            _lastAdShownTime = DateTime.now();
            debugPrint('РСЯ: Межстраничный баннер показан игроку');
          },
          onAdFailedToShow: (error) {
            debugPrint('РСЯ: Ошибка отображения рекламы: $error');
            _interstitialAd = null;
            _loadInterstitial();
          },
          onAdDismissed: () {
            debugPrint('РСЯ: Игрок закрыл рекламу. Возвращаемся в игру.');
            _interstitialAd = null;
            _loadInterstitial();
          },
          onAdClicked: () => debugPrint('РСЯ: Клик по рекламе'),
          onAdImpression: (data) => debugPrint('РСЯ: Показ засчитан в системе Яндекс'),
        ),
      );
    } catch (e) {
      _isLoading = false;
      debugPrint('РСЯ: Не удалось загрузить баннер: $e');

      Future.delayed(const Duration(seconds: 30), () => _loadInterstitial());
    }
  }


  static void maybeShowInterstitial() {

    if (_lastAdShownTime != null) {
      final difference = DateTime.now().difference(_lastAdShownTime!);
      if (difference < const Duration(minutes: 1, seconds: 40)) {
        debugPrint('РСЯ: Показ заблокирован кулдауном. Прошло всего ${difference.inSeconds} сек.');
        return;
      }
    }


    final random = Random();
    if (random.nextDouble() < 0.25) {
      showInterstitial();
    }
  }


  static Future<void> showInterstitial() async {
    if (_interstitialAd != null) {
      await _interstitialAd!.show();
    } else {
      debugPrint('РСЯ: Баннер еще не готов в кэше. Запускаем фоновый прелоад...');
      _loadInterstitial();
    }
  }
}
