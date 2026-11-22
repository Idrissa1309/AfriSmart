import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_dto.freezed.dart';
part 'ai_dto.g.dart';

@freezed
class DomainInfo with _$DomainInfo {
  const factory DomainInfo({
    required String code,
    required String label,
    required String scope,
  }) = _DomainInfo;

  factory DomainInfo.fromJson(Map<String, dynamic> json) =>
      _$DomainInfoFromJson(json);
}

@freezed
class Citation with _$Citation {
  const factory Citation({
    @JsonKey(name: 'chunk_id') String? chunkId,
    required String title,
    required String section,
    @JsonKey(name: 'source_title') @Default('') String sourceTitle,
    @JsonKey(name: 'source_publisher') @Default('') String sourcePublisher,
    @JsonKey(name: 'published_at') String? publishedAt,
  }) = _Citation;

  factory Citation.fromJson(Map<String, dynamic> json) =>
      _$CitationFromJson(json);
}

@freezed
class ChatMessageDto with _$ChatMessageDto {
  const factory ChatMessageDto({
    required String id,
    required String role,
    required String content,
    @Default(<Citation>[]) List<Citation> citations,
    required String createdAt,
  }) = _ChatMessageDto;

  factory ChatMessageDto.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageDtoFromJson(json);
}

@freezed
class ConversationDto with _$ConversationDto {
  const factory ConversationDto({
    required String id,
    required String domain,
    required String title,
    required String createdAt,
    required String updatedAt,
  }) = _ConversationDto;

  factory ConversationDto.fromJson(Map<String, dynamic> json) =>
      _$ConversationDtoFromJson(json);
}

@freezed
class ConversationDetail with _$ConversationDetail {
  const factory ConversationDetail({
    required ConversationDto conversation,
    @Default(<ChatMessageDto>[]) List<ChatMessageDto> messages,
  }) = _ConversationDetail;

  factory ConversationDetail.fromJson(Map<String, dynamic> json) =>
      _$ConversationDetailFromJson(json);
}

/// Événements SSE du chat : meta, safety, abstain, citation, token, done.
sealed class ChatEvent {
  const ChatEvent();

  static ChatEvent? fromSse(String event, Map<String, dynamic> data) =>
      switch (event) {
        'meta' => ChatMetaEvent(
            conversationId: data['conversation_id'] as String,
            domain: data['domain'] as String,
            outcome: data['outcome'] as String,
          ),
        'safety' => ChatSafetyEvent(kind: data['kind'] as String),
        'abstain' => ChatAbstainEvent(reason: data['reason'] as String),
        'citation' =>
          ChatCitationEvent(citation: Citation.fromJson(data)),
        'token' => ChatTokenEvent(text: data['text'] as String),
        'done' => ChatDoneEvent(
            conversationId: data['conversation_id'] as String,
            logId: data['log_id'] as String?,
            outcome: data['outcome'] as String,
            domain: data['domain'] as String,
          ),
        _ => null,
      };
}

class ChatMetaEvent extends ChatEvent {
  final String conversationId;
  final String domain;
  final String outcome;

  const ChatMetaEvent({
    required this.conversationId,
    required this.domain,
    required this.outcome,
  });
}

class ChatSafetyEvent extends ChatEvent {
  final String kind;

  const ChatSafetyEvent({required this.kind});
}

class ChatAbstainEvent extends ChatEvent {
  final String reason;

  const ChatAbstainEvent({required this.reason});
}

class ChatCitationEvent extends ChatEvent {
  final Citation citation;

  const ChatCitationEvent({required this.citation});
}

class ChatTokenEvent extends ChatEvent {
  final String text;

  const ChatTokenEvent({required this.text});
}

class ChatDoneEvent extends ChatEvent {
  final String conversationId;
  final String? logId;
  final String outcome;
  final String domain;

  const ChatDoneEvent({
    required this.conversationId,
    required this.logId,
    required this.outcome,
    required this.domain,
  });
}
