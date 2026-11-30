import 'package:dio/dio.dart';
import '../../../../core/network/api_exception.dart';
import '../../../analytics/data/models/paged_result_model.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource _remoteDataSource;

  NotificationRepositoryImpl({required NotificationRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiUnknownException(message: e.toString());
    }
  }

  @override
  Future<PagedResult<NotificationModel>> getMyNotifications({
    int page = 1,
    int pageSize = 20,
    bool? isRead,
  }) =>
      _guard(() => _remoteDataSource.getMyNotifications(
            page: page,
            pageSize: pageSize,
            isRead: isRead,
          ));

  @override
  Future<int> getUnreadCount() => _guard(_remoteDataSource.getUnreadCount);

  @override
  Future<NotificationModel> markAsRead(String notificationId) =>
      _guard(() => _remoteDataSource.markAsRead(notificationId));

  @override
  Future<int> markAllAsRead() => _guard(_remoteDataSource.markAllAsRead);

  @override
  Future<void> deleteNotification(String notificationId) =>
      _guard(() => _remoteDataSource.deleteNotification(notificationId));
}
