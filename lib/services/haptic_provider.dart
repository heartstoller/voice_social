import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';

class HapticProvider extends ChangeNotifier {
  bool _enabled = true;

  bool get enabled => _enabled;

  void setEnabled(bool value) {
    _enabled = value;
    notifyListeners();
  }

  void light() {
    if (_enabled) _vibrate(50);
  }

  void medium() {
    if (_enabled) _vibrate(100);
  }

  void heavy() {
    if (_enabled) _vibrate(200);
  }

  void selection() {
    if (_enabled) _vibrate(30);
  }

  void _vibrate(int ms) {
    if (!_enabled) return;
    debugPrint('Haptic: vibrating for ${ms}ms');
    Vibration.vibrate(duration: ms, amplitude: 255).catchError((e) {
      debugPrint('Haptic error: $e');
    });
  }
}
