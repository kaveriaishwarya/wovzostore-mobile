import 'package:dio/dio.dart';
import '../../../analytics/data/models/paged_result_model.dart';
import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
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

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final Dio _dio;

  NotificationRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<PagedResult<NotificationModel>> getMyNotifications({
    int page = 1,
    int pageSize = 20,
    bool? isRead,
  }) async {
    final response = await _dio.get(
      '/api/v1/notifications/my',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (isRead != null) 'isRead': isRead,
      },
    );
    return PagedResult<NotificationModel>.fromJson(
      response.data as Map<String, dynamic>,
      NotificationModel.fromJson,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    final response = await _dio.get('/api/v1/notifications/my/unread-count');
    final data = response.data as Map<String, dynamic>;
    final count = data['unreadCount'];
    if (count is int) return count;
    return int.tryParse(count?.toString() ?? '0') ?? 0;
  }

  @override
  Future<NotificationModel> markAsRead(String notificationId) async {
    final response = await _dio.post('/api/v1/notifications/$notificationId/read');
    return NotificationModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<int> markAllAsRead() async {
    final response = await _dio.post('/api/v1/notifications/my/read-all');
    final data = response.data as Map<String, dynamic>;
    final count = data['updatedCount'];
    if (count is int) return count;
    return int.tryParse(count?.toString() ?? '0') ?? 0;
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    await _dio.delete('/api/v1/notifications/$notificationId');
  }
}
