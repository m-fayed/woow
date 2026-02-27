import 'package:flutter_shopppe/core/database/hive_service.dart';

typedef NotificationsUpdateCallback = void Function();

class Notification {
  final String id;
  final String title;
  final String message;
  final String icon;
  final DateTime timestamp;
  bool isRead;

  Notification({
    required this.id,
    required this.title,
    required this.message,
    required this.icon,
    required this.timestamp,
    this.isRead = false,
  });

  /// تحويل إلى JSON لحفظ في Hive
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'icon': icon,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
    };
  }

  /// إنشاء مثيل من JSON
  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: (json['id'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      message: (json['message'] ?? '') as String,
      icon: (json['icon'] ?? '') as String,
      timestamp: json['timestamp'] is String
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      isRead: (json['isRead'] as bool?) ?? false,
    );
  }
}

class NotificationsModel {
  static final NotificationsModel _instance = NotificationsModel._internal();
  final HiveService _hiveService = HiveService();

  factory NotificationsModel() {
    return _instance;
  }

  NotificationsModel._internal();

  final List<Notification> _notifications = [];
  final List<NotificationsUpdateCallback> _listeners = [];

  List<Notification> get notifications => _notifications;
  
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void addListener(NotificationsUpdateCallback callback) {
    _listeners.add(callback);
  }

  void removeListener(NotificationsUpdateCallback callback) {
    _listeners.remove(callback);
  }

  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  /// حفظ الإشعارات في Hive
  Future<void> _saveToHive() async {
    try {
      final notificationsJson = _notifications.map((n) => n.toJson()).toList();
      await _hiveService.saveNotifications(notificationsJson);
    } catch (e) {
      print('❌ خطأ في حفظ الإشعارات: $e');
    }
  }

  /// تحميل الإشعارات من Hive
  Future<void> loadFromHive() async {
    try {
      final notificationsJson = _hiveService.getNotifications();
      _notifications.clear();
      for (var json in notificationsJson) {
        // تحويل آمن من Map<dynamic, dynamic> إلى Map<String, dynamic>
        final safeJson = Map<String, dynamic>.from(json);
        _notifications.add(Notification.fromJson(safeJson));
      }
      _notifyListeners();
      print('✅ تم تحميل الإشعارات من Hive: ${_notifications.length} إشعار');
    } catch (e) {
      print('❌ خطأ في تحميل الإشعارات: $e');
      print('📍 Stack trace: ${StackTrace.current}');
    }
  }

  void addNotification({
    required String title,
    required String message,
    required String icon,
  }) {
    final notification = Notification(
      id: DateTime.now().toString(),
      title: title,
      message: message,
      icon: icon,
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notification);
    _notifyListeners();
    _saveToHive(); // حفظ تلقائياً
  }

  void markAsRead(String notificationId) {
    final notification = _notifications.firstWhere(
      (n) => n.id == notificationId,
      orElse: () => Notification(
        id: '',
        title: '',
        message: '',
        icon: '',
        timestamp: DateTime.now(),
      ),
    );
    if (notification.id.isNotEmpty) {
      notification.isRead = true;
      _notifyListeners();
      _saveToHive(); // حفظ تلقائياً
    }
  }

  void markAllAsRead() {
    for (var notification in _notifications) {
      notification.isRead = true;
    }
    _notifyListeners();
    _saveToHive(); // حفظ تلقائياً
  }

  void clearNotifications() {
    _notifications.clear();
    _notifyListeners();
    _saveToHive(); // حفظ تلقائياً
  }

  void deleteNotification(String notificationId) {
    _notifications.removeWhere((n) => n.id == notificationId);
    _notifyListeners();
    _saveToHive(); // حفظ تلقائياً
  }
}
