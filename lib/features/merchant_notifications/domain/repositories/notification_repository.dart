import '../../../analytics/data/models/paged_result_model.dart';
import '../../data/models/notification_model.dart';

abstract class NotificationRepository {
  Future<PagedResult<NotificationModel>> getMyNotifications({
    int page = 1,
    int pageSize = 20,
    bool? isRead,
  });

  Future<int> getUnreadCount();

  Future<NotificationModel> markAsRead(String notificationId);

  Future<int> markAllAsRead();

  Future<void> deleteNotification(String notificationId);
}
