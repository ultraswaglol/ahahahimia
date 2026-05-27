import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:yandex_mobileads/mobile_ads.dart';

class AdsService {
  static bool _isInitialized = false;
  static InterstitialAd? _interstitialAd;
  static bool _isLoading = false;

  // Хранит метку времени последнего успешного показа рекламы
  static DateTime? _lastAdShownTime;

  // Идентификатор блока полноэкранной рекламы Яндекс
  static String get _interstitialAdUnitId {
    if (kDebugMode) {
      // Для режима отладки используем тестовые ID от Яндекс, чтобы не получить бан за клики по своей рекламе
      return Platform.isAndroid ? 'demo-interstitial-yandex' : 'demo-interstitial-yandex';
    }
    // Твой РЕАЛЬНЫЙ рабочий ID блока для продакшена в RuStore! [2]
    return Platform.isAndroid ? 'R-M-19335892-1' : 'R-I-XXXXXX-X';
  }

  // Запуск инициализации РСЯ (вызывается в main.dart) [2]
  static Future<void> init() async {
    if (_isInitialized) return;
    try {
      // Инициализируем библиотеку (YandexAds в SDK v8)
      await YandexAds.initialize();
      _isInitialized = true;
      debugPrint('РСЯ: SDK успешно инициализирован');
      
      // Сразу запускаем фоновую загрузку первого баннера в кэш
      _loadInterstitial();
    } catch (e) {
      debugPrint('РСЯ: Ошибка инициализации SDK: $e');
    }
  }

  // Фоновая асинхронная загрузка баннера в кэш
  static Future<void> _loadInterstitial() async {
    if (_isLoading || _interstitialAd != null) return;
    _isLoading = true;
    try {
      final adLoader = InterstitialAdLoader(); // Синхронный конструктор в v8
      final adRequest = AdRequest(adUnitId: _interstitialAdUnitId); // Запрос напрямую в v8
      
      // Загружаем баннер
      final ad = await adLoader.loadAd(adRequest: adRequest);
      _interstitialAd = ad;
      _isLoading = false;
      debugPrint('РСЯ: Рекламный баннер успешно кэширован и готов к показу');

      // Навешиваем слушатели событий
      _interstitialAd?.setAdEventListener(
        eventListener: InterstitialAdEventListener(
          onAdShown: () {
            _lastAdShownTime = DateTime.now(); // Запоминаем точное время показа рекламы! [2]
            debugPrint('РСЯ: Межстраничный баннер показан игроку');
          },
          onAdFailedToShow: (error) {
            debugPrint('РСЯ: Ошибка отображения рекламы: $error');
            _interstitialAd = null;
            _loadInterstitial(); // Пробуем перезагрузить
          },
          onAdDismissed: () {
            debugPrint('РСЯ: Игрок закрыл рекламу. Возвращаемся в игру.');
            _interstitialAd = null;
            _loadInterstitial(); // Прелоад следующего баннера в фоне
          },
          onAdClicked: () => debugPrint('РСЯ: Клик по рекламе'),
          onAdImpression: (data) => debugPrint('РСЯ: Показ засчитан в системе Яндекс'),
        ),
      );
    } catch (e) {
      _isLoading = false;
      debugPrint('РСЯ: Не удалось загрузить баннер: $e');
      // При сетевом сбое пробуем перезагрузить через 30 секунд
      Future.delayed(const Duration(seconds: 30), () => _loadInterstitial());
    }
  }

  // Метод триггера рекламы (вызывается при каждом успешном скрещивании мемов)
  static void maybeShowInterstitial() {
    // 1. Проверка кулдауна: не показываем рекламу чаще, чем раз в 1 минуту 40 секунд! [2]
    if (_lastAdShownTime != null) {
      final difference = DateTime.now().difference(_lastAdShownTime!);
      if (difference < const Duration(minutes: 1, seconds: 40)) {
        debugPrint('РСЯ: Показ заблокирован кулдауном. Прошло всего ${difference.inSeconds} сек.');
        return;
      }
    }

    // 2. Если кулдаун прошел — бросаем кубик на 25% шанса показа
    final random = Random();
    if (random.nextDouble() < 0.25) {
      showInterstitial();
    }
  }

  // Непосредственный вызов показа
  static Future<void> showInterstitial() async {
    if (_interstitialAd != null) {
      await _interstitialAd!.show();
    } else {
      debugPrint('РСЯ: Баннер еще не готов в кэше. Запускаем фоновый прелоад...');
      _loadInterstitial();
    }
  }
}