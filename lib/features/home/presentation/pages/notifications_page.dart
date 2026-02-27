import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';
import 'package:flutter_shopppe/features/home/data/models/notifications_model.dart';
import 'package:intl/intl.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late NotificationsModel _notificationsModel;

  @override
  void initState() {
    super.initState();
    _notificationsModel = NotificationsModel();
    _notificationsModel.addListener(_onNotificationsUpdated);
    
    // تأجيل markAllAsRead حتى ينتهي البناء الحالي
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notificationsModel.markAllAsRead();
    });
  }

  void _onNotificationsUpdated() {
    setState(() {});
  }

  @override
  void dispose() {
    _notificationsModel.removeListener(_onNotificationsUpdated);
    super.dispose();
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    } else {
      return DateFormat('dd/MM/yyyy').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'الإشعارات',
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.getTextPrimaryColor(context),
          ),
        ),
        actions: [
          if (_notificationsModel.notifications.isNotEmpty)
            TextButton(
              onPressed: () {
                _notificationsModel.clearNotifications();
              },
              child: Text(
                'مسح الكل',
                style: TextStyle(
                  color: AppColors.error,
                  fontSize: 12.sp,
                ),
              ),
            ),
        ],
      ),
      body: _notificationsModel.notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none_outlined,
                    size: 64.sp,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey.shade600
                        : Colors.grey.shade300,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'لا توجد إشعارات',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getTextSecondaryColor(context),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'سيتم عرض الإشعارات هنا',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.getTextTertiaryColor(context),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(12.w),
              itemCount: _notificationsModel.notifications.length,
              itemBuilder: (context, index) {
                final notification = _notificationsModel.notifications[index];
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade900 : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: notification.isRead
                          ? (isDark ? Colors.grey.shade700 : Colors.grey.shade200)
                          : AppColors.primary.withValues(alpha: 0.2),
                      width: notification.isRead ? 1 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8.r,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48.w,
                        height: 48.w,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Center(
                          child: Icon(
                            _getIconData(notification.icon),
                            color: AppColors.primary,
                            size: 24.sp,
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    notification.title,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.getTextPrimaryColor(context),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (!notification.isRead)
                                  Container(
                                    width: 8.w,
                                    height: 8.w,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              notification.message,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.getTextSecondaryColor(context),
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatTime(notification.timestamp),
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: AppColors.getTextTertiaryColor(context),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    _notificationsModel
                                        .deleteNotification(notification.id);
                                  },
                                  child: Icon(
                                    Icons.close,
                                    size: 16.sp,
                                    color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  IconData _getIconData(String icon) {
    switch (icon) {
      case 'order':
        return Icons.shopping_bag_outlined;
      case 'delivery':
        return Icons.local_shipping_outlined;
      case 'discount':
        return Icons.local_offer_outlined;
      case 'payment':
        return Icons.payment_outlined;
      case 'message':
        return Icons.message_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }
}
