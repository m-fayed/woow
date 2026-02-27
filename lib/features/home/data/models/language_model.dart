import 'package:flutter_shopppe/core/database/hive_service.dart';

typedef LanguageUpdateCallback = void Function();

class LanguageModel {
  static final LanguageModel _instance = LanguageModel._internal();

  factory LanguageModel() {
    return _instance;
  }

  LanguageModel._internal();

  late String _currentLanguage;
  final List<LanguageUpdateCallback> _listeners = [];
  final HiveService _hiveService = HiveService();

  String get currentLanguage => _currentLanguage;

  /// تهيئة اللغة من Hive
  Future<void> initialize() async {
    _currentLanguage = _hiveService.getLanguage();
  }

  void addListener(LanguageUpdateCallback callback) {
    _listeners.add(callback);
  }

  void removeListener(LanguageUpdateCallback callback) {
    _listeners.remove(callback);
  }

  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  Future<void> changeLanguage(String language) async {
    if (_currentLanguage != language) {
      _currentLanguage = language;
      // حفظ اللغة في Hive
      await _hiveService.setLanguage(language);
      _notifyListeners();
    }
  }
}
