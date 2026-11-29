import 'dart:convert';

import 'package:dio/dio.dart';

import 'ai_dto.dart';

class AiApi {
  final Dio _dio;

  AiApi(this._dio);

  Future<List<DomainInfo>> listDomains() async {
    final response = await _dio.get('/ai/domains');
    return (response.data as List)
        .map((item) => DomainInfo.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<ConversationDto>> listConversations() async {
    final response = await _dio.get('/ai/conversations');
    return (response.data as List)
        .map((item) =>
            ConversationDto.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<ConversationDetail> getConversation(String id) async {
    final response = await _dio.get('/ai/conversations/$id');
    return ConversationDetail.fromJson(
        (response.data as Map).cast<String, dynamic>());
  }

  Future<void> deleteConversation(String id) async {
    await _dio.delete('/ai/conversations/$id');
  }

  /// Chat en SSE : un flux d'événements parsés depuis le corps streamé.
  /// Le pipeline serveur (RAG cloisonné, garde-fous, journalisation) est
  /// exécuté avant le streaming ; le client rejoue les événements.
  Stream<ChatEvent> sendChat({
    required String content,
    String? domain,
    String? conversationId,
  }) async* {
    final response = await _dio.post(
      '/ai/chat',
      data: {
        'content': content,
        'domain': ?domain,
        'conversation_id': ?conversationId,
      },
      options: Options(
        responseType: ResponseType.stream,
        headers: {'Accept': 'text/event-stream'},
      ),
    );

    final body = response.data as ResponseBody;
    final blocks = utf8.decoder.bind(body.stream as Stream<List<int>>);
    var buffer = '';
    await for (final text in blocks) {
      buffer += text;
      while (true) {
        final separator = buffer.indexOf('\n\n');
        if (separator < 0) break;
        final block = buffer.substring(0, separator);
        buffer = buffer.substring(separator + 2);
        final parsed = _parseBlock(block);
        if (parsed != null) yield parsed;
      }
    }
  }

  ChatEvent? _parseBlock(String block) {
    String? event;
    Map<String, dynamic>? data;
    for (final line in block.split('\n')) {
      if (line.startsWith('event: ')) {
        event = line.substring(7);
      } else if (line.startsWith('data: ')) {
        data = jsonDecode(line.substring(6)) as Map<String, dynamic>;
      }
    }
    if (event == null || data == null) return null;
    return ChatEvent.fromSse(event, data);
  }
}
