import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'notification_dto.dart';
import 'notifications_api.dart';

class NotificationsRepository {
  final NotificationsApi _api;

  NotificationsRepository(this._api);

  Future<List<NotificationDto>> list() async {
    try {
      return await _api.list();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> markRead(String id) async {
    try {
      await _api.markRead(id);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<void> markAllRead() async {
    try {
      await _api.markAllRead();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
