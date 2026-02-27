import 'package:hive_flutter/hive_flutter.dart';

/// خدمة Hive للتعامل مع حفظ واسترجاع البيانات
class HiveService {
  static final HiveService _instance = HiveService._internal();

  // أسماء boxes
  static const String _preferencesBoxName = 'preferences';
  static const String _cartBoxName = 'cart';
  static const String _favoritesBoxName = 'favorites';
  static const String _notificationsBoxName = 'notifications';
  static const String _ordersBoxName = 'orders';
  static const String _addressesBoxName = 'addresses';

  // مفاتيح البيانات
  static const String _languageKey = 'language';
  static const String _darkModeKey = 'darkMode';
  static const String _userEmailKey = 'userEmail';

  late Box _preferencesBox;
  late Box _cartBox;
  late Box _favoritesBox;
  late Box _notificationsBox;
  late Box _ordersBox;
  late Box _addressesBox;

  factory HiveService() {
    return _instance;
  }

  HiveService._internal();

  /// تهيئة Hive وفتح جميع الـ boxes
  Future<void> initialize() async {
    try {
      await Hive.initFlutter();
      
      // فتح الـ boxes
      _preferencesBox = await Hive.openBox(_preferencesBoxName);
      _cartBox = await Hive.openBox(_cartBoxName);
      _favoritesBox = await Hive.openBox(_favoritesBoxName);
      _notificationsBox = await Hive.openBox(_notificationsBoxName);
      _ordersBox = await Hive.openBox(_ordersBoxName);
      _addressesBox = await Hive.openBox(_addressesBoxName);

      print('✅ تم تهيئة Hive بنجاح');
    } catch (e) {
      print('❌ خطأ في تهيئة Hive: $e');
      rethrow;
    }
  }

  // ============ Preferences Box ============

  /// حفظ اللغة
  Future<void> setLanguage(String language) async {
    try {
      await _preferencesBox.put(_languageKey, language);
      print('✅ تم حفظ اللغة: $language');
    } catch (e) {
      print('❌ خطأ في حفظ اللغة: $e');
    }
  }

  /// جلب اللغة المحفوظة (افتراضي: 'en')
  String getLanguage() {
    try {
      return _preferencesBox.get(_languageKey, defaultValue: 'en') as String;
    } catch (e) {
      print('❌ خطأ في جلب اللغة: $e');
      return 'en';
    }
  }

  /// حفظ حالة Dark Mode
  Future<void> setDarkMode(bool isDarkMode) async {
    try {
      await _preferencesBox.put(_darkModeKey, isDarkMode);
      print('✅ تم حفظ حالة Dark Mode: $isDarkMode');
    } catch (e) {
      print('❌ خطأ في حفظ Dark Mode: $e');
    }
  }

  /// جلب حالة Dark Mode المحفوظة (افتراضي: false)
  bool getDarkMode() {
    try {
      return _preferencesBox.get(_darkModeKey, defaultValue: false) as bool;
    } catch (e) {
      print('❌ خطأ في جلب Dark Mode: $e');
      return false;
    }
  }

  /// حفظ بريد المستخدم
  Future<void> setUserEmail(String email) async {
    try {
      await _preferencesBox.put(_userEmailKey, email);
      print('✅ تم حفظ بريد المستخدم: $email');
    } catch (e) {
      print('❌ خطأ في حفظ البريد: $e');
    }
  }

  /// جلب بريد المستخدم
  String? getUserEmail() {
    try {
      return _preferencesBox.get(_userEmailKey) as String?;
    } catch (e) {
      print('❌ خطأ في جلب البريد: $e');
      return null;
    }
  }

  /// حذف بيانات المستخدم (عند تسجيل الخروج)
  Future<void> clearUserData() async {
    try {
      await _preferencesBox.delete(_userEmailKey);
      print('✅ تم حذف بيانات المستخدم');
    } catch (e) {
      print('❌ خطأ في حذف البيانات: $e');
    }
  }

  // ============ Cart Box ============

  /// حفظ السلة (كقائمة JSON)
  Future<void> saveCart(List<Map<String, dynamic>> cartItems) async {
    try {
      await _cartBox.put('items', cartItems);
      print('✅ تم حفظ السلة: ${cartItems.length} منتج');
    } catch (e) {
      print('❌ خطأ في حفظ السلة: $e');
    }
  }

  /// جلب السلة المحفوظة
  List<Map<String, dynamic>> getCart() {
    try {
      final rawItems = _cartBox.get('items', defaultValue: []);
      if (rawItems == null || (rawItems as List).isEmpty) return [];
      
      final items = List<Map<String, dynamic>>.from(
        (rawItems as List).map((item) => Map<String, dynamic>.from(item as Map))
      );
      print('✅ تم جلب السلة: ${items.length} منتج');
      return items;
    } catch (e) {
      print('❌ خطأ في جلب السلة: $e');
      return [];
    }
  }

  /// حذف السلة
  Future<void> clearCart() async {
    try {
      await _cartBox.delete('items');
      print('✅ تم حذف السلة');
    } catch (e) {
      print('❌ خطأ في حذف السلة: $e');
    }
  }

  // ============ Favorites Box ============

  /// حفظ المفضلة (كقائمة JSON كاملة)
  Future<void> saveFavorites(List<Map<String, dynamic>> favorites) async {
    try {
      await _favoritesBox.put('items', favorites);
      print('✅ تم حفظ المفضلة: ${favorites.length} منتج');
    } catch (e) {
      print('❌ خطأ في حفظ المفضلة: $e');
    }
  }

  /// جلب المفضلة المحفوظة (كقائمة JSON كاملة)
  List<Map<String, dynamic>> getFavorites() {
    try {
      final rawItems = _favoritesBox.get('items', defaultValue: []);
      if (rawItems == null || (rawItems as List).isEmpty) return [];
      
      final items = List<Map<String, dynamic>>.from(
        (rawItems as List).map((item) => Map<String, dynamic>.from(item as Map))
      );
      print('✅ تم جلب المفضلة: ${items.length} منتج');
      return items;
    } catch (e) {
      print('❌ خطأ في جلب المفضلة: $e');
      return [];
    }
  }

  /// حذف جميع المفضلة
  Future<void> clearFavorites() async {
    try {
      await _favoritesBox.delete('items');
      print('✅ تم حذف المفضلة');
    } catch (e) {
      print('❌ خطأ في حذف المفضلة: $e');
    }
  }

  // ============ Notifications Box ============

  /// حفظ الإشعارات (كقائمة JSON كاملة)
  Future<void> saveNotifications(List<Map<String, dynamic>> notifications) async {
    try {
      await _notificationsBox.put('notifications', notifications);
      print('✅ تم حفظ الإشعارات: ${notifications.length} إشعار');
    } catch (e) {
      print('❌ خطأ في حفظ الإشعارات: $e');
    }
  }

  /// جلب الإشعارات المحفوظة
  List<Map<String, dynamic>> getNotifications() {
    try {
      final rawItems = _notificationsBox.get('notifications', defaultValue: []);
      if (rawItems == null || (rawItems as List).isEmpty) return [];
      
      final notifications = List<Map<String, dynamic>>.from(
        (rawItems as List).map((item) => Map<String, dynamic>.from(item as Map))
      );
      print('✅ تم جلب الإشعارات: ${notifications.length} إشعار');
      return notifications;
    } catch (e) {
      print('❌ خطأ في جلب الإشعارات: $e');
      return [];
    }
  }

  /// حذف جميع الإشعارات
  Future<void> clearNotifications() async {
    try {
      await _notificationsBox.delete('notifications');
      print('✅ تم حذف الإشعارات');
    } catch (e) {
      print('❌ خطأ في حذف الإشعارات: $e');
    }
  }

  /// حفظ عدد الإشعارات غير المقروءة
  Future<void> setUnreadNotificationsCount(int count) async {
    try {
      await _notificationsBox.put('unread_count', count);
    } catch (e) {
      print('❌ خطأ: $e');
    }
  }

  /// جلب عدد الإشعارات غير المقروءة
  int getUnreadNotificationsCount() {
    try {
      return _notificationsBox.get('unread_count', defaultValue: 0) as int;
    } catch (e) {
      return 0;
    }
  }

  // ============ Orders Box ============

  /// حفظ الطلبات (كقائمة JSON)
  Future<void> saveOrders(List<Map<String, dynamic>> orders) async {
    try {
      await _ordersBox.put('orders', orders);
      print('✅ تم حفظ الطلبات: ${orders.length} طلب');
    } catch (e) {
      print('❌ خطأ في حفظ الطلبات: $e');
    }
  }

  /// جلب الطلبات المحفوظة
  List<Map<String, dynamic>> getOrders() {
    try {
      final rawItems = _ordersBox.get('orders', defaultValue: []);
      if (rawItems == null || (rawItems as List).isEmpty) return [];
      
      final orders = List<Map<String, dynamic>>.from(
        (rawItems as List).map((item) => Map<String, dynamic>.from(item as Map))
      );
      print('✅ تم جلب الطلبات: ${orders.length} طلب');
      return orders;
    } catch (e) {
      print('❌ خطأ في جلب الطلبات: $e');
      return [];
    }
  }

  /// حذف جميع الطلبات
  Future<void> clearOrders() async {
    try {
      await _ordersBox.delete('orders');
      print('✅ تم حذف الطلبات');
    } catch (e) {
      print('❌ خطأ في حذف الطلبات: $e');
    }
  }

  // ============ Addresses Box ============

  /// حفظ العناوين (كقائمة JSON)
  Future<void> saveAddresses(List<Map<String, dynamic>> addresses) async {
    try {
      await _addressesBox.put('addresses', addresses);
      print('✅ تم حفظ العناوين: ${addresses.length} عنوان');
    } catch (e) {
      print('❌ خطأ في حفظ العناوين: $e');
    }
  }

  /// جلب العناوين المحفوظة
  List<Map<String, dynamic>> getAddresses() {
    try {
      final rawItems = _addressesBox.get('addresses', defaultValue: []);
      if (rawItems == null || (rawItems as List).isEmpty) return [];
      
      final addresses = List<Map<String, dynamic>>.from(
        (rawItems as List).map((item) => Map<String, dynamic>.from(item as Map))
      );
      print('✅ تم جلب العناوين: ${addresses.length} عنوان');
      return addresses;
    } catch (e) {
      print('❌ خطأ في جلب العناوين: $e');
      return [];
    }
  }

  /// حذف جميع العناوين
  Future<void> clearAddresses() async {
    try {
      await _addressesBox.delete('addresses');
      print('✅ تم حذف العناوين');
    } catch (e) {
      print('❌ خطأ في حذف العناوين: $e');
    }
  }

  // ============ Utility ============

  /// حذف جميع البيانات (Reset التطبيق)
  Future<void> clearAll() async {
    try {
      await _preferencesBox.clear();
      await _cartBox.clear();
      await _favoritesBox.clear();
      await _notificationsBox.clear();
      print('✅ تم حذف جميع البيانات');
    } catch (e) {
      print('❌ خطأ في حذف البيانات: $e');
    }
  }

  /// إغلاق جميع الـ boxes (عند إغلاق التطبيق)
  Future<void> close() async {
    try {
      await Hive.close();
      print('✅ تم إغلاق Hive');
    } catch (e) {
      print('❌ خطأ في إغلاق Hive: $e');
    }
  }
}
