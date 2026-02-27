import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_shopppe/features/home/data/models/notifications_model.dart';

// Global notification model instance
final notificationsModel = NotificationsModel();

/// Firebase Cloud Messaging Notification Service
/// يتعامل مع استقبال الإشعارات من Firebase
class FirebaseNotificationService {
  static final FirebaseNotificationService _instance =
      FirebaseNotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  factory FirebaseNotificationService() {
    return _instance;
  }

  FirebaseNotificationService._internal();

  /// تهيئة الخدمة
  Future<void> initialize() async {
    try {
      // طلب إذن من المستخدم (مهم في iOS)
      NotificationSettings settings =
          await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ تم منح إذن الإشعارات');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        print('⚠️ تم منح إذن مؤقت');
      } else {
        print('❌ تم رفض إذن الإشعارات');
      }

      // الحصول على معرّف الجهاز (FCM Token)
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        print('🔑 FCM Token: $token');
        // يمكنك إرسال هذا الـ token إلى سيرفرك
      }

      // معالجة الإشعارات عند الضغط عليها
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _handleNotificationTap(message);
      });

      // معالجة الإشعارات في foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _handleForegroundNotification(message);
      });

      // معالجة الإشعارات في background
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // التحقق من إذا كان هناك إشعار انفتح التطبيق بسببه
      RemoteMessage? initialMessage =
          await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }

      print('✅ تم تهيئة Firebase Notification Service');
    } catch (e) {
      print('❌ خطأ في تهيئة Firebase Notification Service: $e');
    }
  }

  /// معالجة الإشعارات عندما يكون التطبيق مفتوح
  Future<void> _handleForegroundNotification(RemoteMessage message) async {
    print('📬 إشعار في الـ Foreground');
    print('العنوان: ${message.notification?.title}');
    print('الرسالة: ${message.notification?.body}');

    // إضافة الإشعار إلى النموذج المحلي
    notificationsModel.addNotification(
      title: message.notification?.title ?? 'إشعار جديد',
      message: message.notification?.body ?? '',
      icon: message.notification?.android?.smallIcon ?? 'app_icon',
    );
  }

  /// معالجة الضغط على الإشعار
  Future<void> _handleNotificationTap(RemoteMessage message) async {
    print('👆 تم الضغط على الإشعار');
    print('البيانات الإضافية: ${message.data}');

    // إضافة الإشعار إلى النموذج المحلي
    notificationsModel.addNotification(
      title: message.notification?.title ?? 'إشعار جديد',
      message: message.notification?.body ?? '',
      icon: message.notification?.android?.smallIcon ?? 'app_icon',
    );

    // يمكنك التعامل مع البيانات الإضافية هنا
    // مثل الذهاب إلى صفحة معينة عند الضغط على إشعار معين
    if (message.data.isNotEmpty) {
      _handleNotificationData(message.data);
    }
  }

  /// معالج البيانات الإضافية في الإشعار
  void _handleNotificationData(Map<String, dynamic> data) {
    // مثال: إذا كان الإشعار عن منتج معين
    if (data['productId'] != null) {
      print('🛍️ الانتقال إلى منتج: ${data['productId']}');
      // يمكن إضافة navigation هنا
    }

    // مثال: إذا كان الإشعار عن طلب معين
    if (data['orderId'] != null) {
      print('📦 الانتقال إلى طلب: ${data['orderId']}');
      // يمكن إضافة navigation هنا
    }
  }

  /// الحصول على FCM Token الحالي
  Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      print('❌ خطأ في الحصول على FCM Token: $e');
      return null;
    }
  }

  /// الاستماع إلى تغييرات FCM Token
  /// (يتغير Token في بعض الحالات)
  void listenToTokenChanges(Function(String) onTokenChange) {
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('🔄 تم تحديث FCM Token: $newToken');
      onTokenChange(newToken);
    });
  }

  /// تفعيل/تعطيل الإشعارات
  Future<void> enableNotifications() async {
    try {
      await _firebaseMessaging.setAutoInitEnabled(true);
      print('✅ تم تفعيل الإشعارات');
    } catch (e) {
      print('❌ خطأ في تفعيل الإشعارات: $e');
    }
  }

  Future<void> disableNotifications() async {
    try {
      await _firebaseMessaging.setAutoInitEnabled(false);
      print('✅ تم تعطيل الإشعارات');
    } catch (e) {
      print('❌ خطأ في تعطيل الإشعارات: $e');
    }
  }
}

/// معالج الإشعارات في الخلفية (Background)
/// يجب أن تكون دالة top-level
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📬 إشعار في الـ Background');
  print('العنوان: ${message.notification?.title}');
  print('الرسالة: ${message.notification?.body}');

  // إضافة الإشعار إلى النموذج
  notificationsModel.addNotification(
    title: message.notification?.title ?? 'إشعار جديد',
    message: message.notification?.body ?? '',
    icon: message.notification?.android?.smallIcon ?? 'app_icon',
  );
}
