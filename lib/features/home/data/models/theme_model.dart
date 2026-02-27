import 'package:flutter_shopppe/core/database/hive_service.dart';

typedef ThemeUpdateCallback = void Function();

class ThemeModel {
  static final ThemeModel _instance = ThemeModel._internal();

  factory ThemeModel() {
    return _instance;
  }

  ThemeModel._internal();

  late bool _isDarkMode;
  final List<ThemeUpdateCallback> _listeners = [];
  final HiveService _hiveService = HiveService();

  bool get isDarkMode => _isDarkMode;

  /// تهيئة حالة Dark Mode من Hive
  Future<void> initialize() async {
    _isDarkMode = _hiveService.getDarkMode();
  }

  void addListener(ThemeUpdateCallback callback) {
    _listeners.add(callback);
  }

  void removeListener(ThemeUpdateCallback callback) {
    _listeners.remove(callback);
  }

  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    // حفظ الحالة في Hive
    await _hiveService.setDarkMode(_isDarkMode);
    _notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode != value) {
      _isDarkMode = value;
      // حفظ الحالة في Hive
      await _hiveService.setDarkMode(value);
      _notifyListeners();
    }
  }
}
