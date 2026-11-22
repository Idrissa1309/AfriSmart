// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DomainInfoImpl _$$DomainInfoImplFromJson(Map<String, dynamic> json) =>
    _$DomainInfoImpl(
      code: json['code'] as String,
      label: json['label'] as String,
      scope: json['scope'] as String,
    );

Map<String, dynamic> _$$DomainInfoImplToJson(_$DomainInfoImpl instance) =>
    <String, dynamic>{
      'code': instance.code,
      'label': instance.label,
      'scope': instance.scope,
    };

_$CitationImpl _$$CitationImplFromJson(Map<String, dynamic> json) =>
    _$CitationImpl(
      chunkId: json['chunk_id'] as String?,
      title: json['title'] as String,
      section: json['section'] as String,
      sourceTitle: json['source_title'] as String? ?? '',
      sourcePublisher: json['source_publisher'] as String? ?? '',
      publishedAt: json['published_at'] as String?,
    );

Map<String, dynamic> _$$CitationImplToJson(_$CitationImpl instance) =>
    <String, dynamic>{
      'chunk_id': instance.chunkId,
      'title': instance.title,
      'section': instance.section,
      'source_title': instance.sourceTitle,
      'source_publisher': instance.sourcePublisher,
      'published_at': instance.publishedAt,
    };

_$ChatMessageDtoImpl _$$ChatMessageDtoImplFromJson(Map<String, dynamic> json) =>
    _$ChatMessageDtoImpl(
      id: json['id'] as String,
      role: json['role'] as String,
      content: json['content'] as String,
      citations:
          (json['citations'] as List<dynamic>?)
              ?.map((e) => Citation.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <Citation>[],
      createdAt: json['createdAt'] as String,
    );

Map<String, dynamic> _$$ChatMessageDtoImplToJson(
  _$ChatMessageDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'role': instance.role,
  'content': instance.content,
  'citations': instance.citations,
  'createdAt': instance.createdAt,
};

_$ConversationDtoImpl _$$ConversationDtoImplFromJson(
  Map<String, dynamic> json,
) => _$ConversationDtoImpl(
  id: json['id'] as String,
  domain: json['domain'] as String,
  title: json['title'] as String,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$$ConversationDtoImplToJson(
  _$ConversationDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'domain': instance.domain,
  'title': instance.title,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

_$ConversationDetailImpl _$$ConversationDetailImplFromJson(
  Map<String, dynamic> json,
) => _$ConversationDetailImpl(
  conversation: ConversationDto.fromJson(
    json['conversation'] as Map<String, dynamic>,
  ),
  messages:
      (json['messages'] as List<dynamic>?)
          ?.map((e) => ChatMessageDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ChatMessageDto>[],
);

Map<String, dynamic> _$$ConversationDetailImplToJson(
  _$ConversationDetailImpl instance,
) => <String, dynamic>{
  'conversation': instance.conversation,
  'messages': instance.messages,
};
