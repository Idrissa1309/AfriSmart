// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$HealthSourceImpl _$$HealthSourceImplFromJson(Map<String, dynamic> json) =>
    _$HealthSourceImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      publisher: json['publisher'] as String,
      url: json['url'] as String?,
      kind: json['kind'] as String,
    );

Map<String, dynamic> _$$HealthSourceImplToJson(_$HealthSourceImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'publisher': instance.publisher,
      'url': instance.url,
      'kind': instance.kind,
    };

_$HealthDiseaseImpl _$$HealthDiseaseImplFromJson(Map<String, dynamic> json) =>
    _$HealthDiseaseImpl(
      slug: json['slug'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      summary: json['summary'] as String,
      symptoms:
          (json['symptoms'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      warningSigns:
          (json['warning_signs'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      prevention:
          (json['prevention'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      nutrition: json['nutrition'] as String?,
      sources:
          (json['sources'] as List<dynamic>?)
              ?.map((e) => HealthSource.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <HealthSource>[],
      reviewedAt: json['reviewed_at'] == null
          ? null
          : DateTime.parse(json['reviewed_at'] as String),
      nextRevisionDate: json['next_revision_date'] == null
          ? null
          : DateTime.parse(json['next_revision_date'] as String),
      publishedAt: json['published_at'] == null
          ? null
          : DateTime.parse(json['published_at'] as String),
    );

Map<String, dynamic> _$$HealthDiseaseImplToJson(_$HealthDiseaseImpl instance) =>
    <String, dynamic>{
      'slug': instance.slug,
      'title': instance.title,
      'category': instance.category,
      'summary': instance.summary,
      'symptoms': instance.symptoms,
      'warning_signs': instance.warningSigns,
      'prevention': instance.prevention,
      'nutrition': instance.nutrition,
      'sources': instance.sources,
      'reviewed_at': instance.reviewedAt?.toIso8601String(),
      'next_revision_date': instance.nextRevisionDate?.toIso8601String(),
      'published_at': instance.publishedAt?.toIso8601String(),
    };

_$EmergencyContactImpl _$$EmergencyContactImplFromJson(
  Map<String, dynamic> json,
) => _$EmergencyContactImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  category: json['category'] as String,
  region: json['region'] as String?,
  description: json['description'] as String?,
  sortOrder: (json['sort_order'] as num).toInt(),
);

Map<String, dynamic> _$$EmergencyContactImplToJson(
  _$EmergencyContactImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
  'category': instance.category,
  'region': instance.region,
  'description': instance.description,
  'sort_order': instance.sortOrder,
};
