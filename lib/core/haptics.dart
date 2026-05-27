import 'package:flutter/services.dart';

class HapticsHelper {
  static void triggerSuccess() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.mediumImpact();
    });
  }

  static void triggerLight() {
    HapticFeedback.lightImpact();
  }

  static void triggerFailure() {
    HapticFeedback.vibrate();
  }
}
