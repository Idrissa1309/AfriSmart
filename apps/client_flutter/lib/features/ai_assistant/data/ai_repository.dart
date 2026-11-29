import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'ai_api.dart';
import 'ai_dto.dart';

class AiRepository {
  final AiApi _api;

  AiRepository(this._api);

  Future<List<DomainInfo>> listDomains() async {
    try {
      return await _api.listDomains();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Stream<ChatEvent> sendChat({
    required String content,
    String? domain,
    String? conversationId,
  }) async* {
    try {
      yield* _api.sendChat(
        content: content,
        domain: domain,
        conversationId: conversationId,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<ConversationDto>> listConversations() async {
    try {
      return await _api.listConversations();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<ConversationDetail> getConversation(String id) async {
    try {
      return await _api.getConversation(id);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> deleteConversation(String id) async {
    try {
      await _api.deleteConversation(id);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
