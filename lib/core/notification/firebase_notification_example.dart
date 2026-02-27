import 'package:flutter_shopppe/core/notification/firebase_notification_service.dart';
import 'package:flutter_shopppe/features/home/data/models/notifications_model.dart';

/// مثال عملي على كيفية استخدام Firebase Notification Service

class FirebaseNotificationExample {
  /// الحصول على FCM Token وحفظه
  static Future<void> getAndSaveToken() async {
    try {
      String? token = await FirebaseNotificationService().getToken();
      
      if (token != null) {
        print('✅ FCM Token: $token');
        // هنا يجب إرسال الـ Token إلى السيرفر الخاص بك
        // await api.saveUserToken(token);
      }
    } catch (e) {
      print('❌ خطأ في الحصول على Token: $e');
    }
  }

  /// الاستماع لتغييرات الـ Token
  static void listenForTokenChanges() {
    FirebaseNotificationService().listenToTokenChanges((newToken) {
      print('🔄 تم تحديث Token: $newToken');
      // أرسل الـ Token الجديد إلى السيرفر
      // await api.updateUserToken(newToken);
    });
  }

  /// تفعيل الإشعارات
  static Future<void> enableNotifications() async {
    try {
      await FirebaseNotificationService().enableNotifications();
      print('✅ تم تفعيل الإشعارات');
    } catch (e) {
      print('❌ خطأ في تفعيل الإشعارات: $e');
    }
  }

  /// تعطيل الإشعارات
  static Future<void> disableNotifications() async {
    try {
      await FirebaseNotificationService().disableNotifications();
      print('✅ تم تعطيل الإشعارات');
    } catch (e) {
      print('❌ خطأ في تعطيل الإشعارات: $e');
    }
  }

  /// الوصول إلى الإشعارات المحلية
  static List<Notification> getAllNotifications() {
    return notificationsModel.notifications;
  }

  /// الحصول على عدد الإشعارات غير المقروءة
  static int getUnreadCount() {
    return notificationsModel.unreadCount;
  }

  /// وضع علامة على إشعار بأنه مقروء
  static void markNotificationAsRead(String notificationId) {
    notificationsModel.markAsRead(notificationId);
  }

  /// وضع علامة على جميع الإشعارات بأنها مقروءة
  static void markAllNotificationsAsRead() {
    notificationsModel.markAllAsRead();
  }

  /// حذف إشعار معين
  static void deleteNotification(String notificationId) {
    notificationsModel.deleteNotification(notificationId);
  }

  /// مسح جميع الإشعارات
  static void clearAllNotifications() {
    notificationsModel.clearNotifications();
  }

  /// إضافة listener للإشعارات الجديدة
  static void addNotificationListener(Function() onNotificationReceived) {
    notificationsModel.addListener(onNotificationReceived);
  }

  /// إزالة listener
  static void removeNotificationListener(Function() onNotificationReceived) {
    notificationsModel.removeListener(onNotificationReceived);
  }

  /// مثال عملي: عرض الإشعارات في الـ UI
  static void printAllNotifications() {
    final notifications = getAllNotifications();
    
    print('\n📬 قائمة الإشعارات:');
    print('عدد الإشعارات: ${notifications.length}');
    print('الإشعارات غير المقروءة: ${getUnreadCount()}');
    print('---');
    
    for (var notification in notifications) {
      print('📌 ${notification.title}');
      print('   ${notification.message}');
      print('   الحالة: ${notification.isRead ? 'مقروء' : 'لم يقرأ'}');
      print('   الوقت: ${notification.timestamp}');
      print('');
    }
  }

  /// إرسال إشعار تجريبي محلي
  /// (للاختبار بدون الحاجة إلى Firebase)
  static void sendTestNotification() {
    notificationsModel.addNotification(
      title: 'إشعار تجريبي',
      message: 'هذا إشعار للاختبار',
      icon: 'test_icon',
    );
    print('✅ تم إرسال إشعار تجريبي');
  }
}

/// مثال على الاستخدام في التطبيق:
/*
// في main.dart أو في أي صفحة:

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // تهيئة Firebase Notifications
  await FirebaseNotificationService().initialize();
  
  // الحصول على Token وحفظه
  FirebaseNotificationExample.getAndSaveToken();
  
  // الاستماع لتغييرات Token
  FirebaseNotificationExample.listenForTokenChanges();
  
  runApp(const MyApp());
}

// في صفحة الإعدادات:
class SettingsPage extends StatefulWidget {
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الإعدادات')),
      body: Column(
        children: [
          SwitchListTile(
            title: Text('الإشعارات'),
            value: _notificationsEnabled,
            onChanged: (value) async {
              setState(() => _notificationsEnabled = value);
              
              if (value) {
                await FirebaseNotificationExample.enableNotifications();
              } else {
                await FirebaseNotificationExample.disableNotifications();
              }
            },
          ),
          ListTile(
            title: Text('عرض جميع الإشعارات'),
            onTap: () {
              FirebaseNotificationExample.printAllNotifications();
            },
          ),
          ListTile(
            title: Text('إرسال إشعار تجريبي'),
            onTap: () {
              FirebaseNotificationExample.sendTestNotification();
            },
          ),
        ],
      ),
    );
  }
}

// في صفحة الإشعارات:
class NotificationsPage extends StatefulWidget {
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    // الاستماع للإشعارات الجديدة
    FirebaseNotificationExample.addNotificationListener(_onNotificationReceived);
  }

  void _onNotificationReceived() {
    setState(() {});
  }

  @override
  void dispose() {
    FirebaseNotificationExample.removeNotificationListener(_onNotificationReceived);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifications = FirebaseNotificationExample.getAllNotifications();
    
    return Scaffold(
      appBar: AppBar(
        title: Text('الإشعارات (${FirebaseNotificationExample.getUnreadCount()})'),
      ),
      body: ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return ListTile(
            title: Text(notification.title),
            subtitle: Text(notification.message),
            trailing: IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                FirebaseNotificationExample.deleteNotification(notification.id);
                setState(() {});
              },
            ),
            onTap: () {
              FirebaseNotificationExample.markNotificationAsRead(notification.id);
              setState(() {});
            },
          );
        },
      ),
    );
  }
}
*/
