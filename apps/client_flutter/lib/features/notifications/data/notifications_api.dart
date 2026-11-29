import 'package:dio/dio.dart';

import 'notification_dto.dart';

class NotificationsApi {
  final Dio _dio;

  NotificationsApi(this._dio);

  Future<List<NotificationDto>> list() async {
    final response = await _dio.get('/notifications');
    return (response.data as List)
        .map((item) =>
            NotificationDto.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<void> markRead(String id) async {
    await _dio.patch('/notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await _dio.patch('/notifications/read-all');
  }
}
