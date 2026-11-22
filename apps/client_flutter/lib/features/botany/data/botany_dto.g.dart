// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'botany_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BotanicalSourceImpl _$$BotanicalSourceImplFromJson(
  Map<String, dynamic> json,
) => _$BotanicalSourceImpl(
  id: json['id'] as String,
  title: json['title'] as String,
  publisher: json['publisher'] as String,
  url: json['url'] as String?,
  kind: json['kind'] as String,
);

Map<String, dynamic> _$$BotanicalSourceImplToJson(
  _$BotanicalSourceImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'publisher': instance.publisher,
  'url': instance.url,
  'kind': instance.kind,
};

_$PlantBenefitImpl _$$PlantBenefitImplFromJson(Map<String, dynamic> json) =>
    _$PlantBenefitImpl(
      label: json['label'] as String,
      level: json['level'] as String,
    );

Map<String, dynamic> _$$PlantBenefitImplToJson(_$PlantBenefitImpl instance) =>
    <String, dynamic>{'label': instance.label, 'level': instance.level};

_$PlantPreparationImpl _$$PlantPreparationImplFromJson(
  Map<String, dynamic> json,
) => _$PlantPreparationImpl(
  name: json['name'] as String,
  kind: json['kind'] as String,
  ingredients:
      (json['ingredients'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  steps:
      (json['steps'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
);

Map<String, dynamic> _$$PlantPreparationImplToJson(
  _$PlantPreparationImpl instance,
) => <String, dynamic>{
  'name': instance.name,
  'kind': instance.kind,
  'ingredients': instance.ingredients,
  'steps': instance.steps,
};

_$BotanicalPlantImpl _$$BotanicalPlantImplFromJson(Map<String, dynamic> json) =>
    _$BotanicalPlantImpl(
      slug: json['slug'] as String,
      scientificName: json['scientific_name'] as String,
      commonName: json['common_name'] as String?,
      family: json['family'] as String?,
      nameWolof: json['name_wolof'] as String?,
      namePulaar: json['name_pulaar'] as String?,
      category: json['category'] as String,
      region: json['region'] as String?,
      description: json['description'] as String,
      habitat: json['habitat'] as String?,
      benefits:
          (json['benefits'] as List<dynamic>?)
              ?.map((e) => PlantBenefit.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PlantBenefit>[],
      traditionalUsages:
          (json['traditional_usages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      precautions:
          (json['precautions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      safetyEstablished: json['safety_established'] as bool? ?? false,
      preparations:
          (json['preparations'] as List<dynamic>?)
              ?.map((e) => PlantPreparation.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <PlantPreparation>[],
      sources:
          (json['sources'] as List<dynamic>?)
              ?.map((e) => BotanicalSource.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BotanicalSource>[],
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

Map<String, dynamic> _$$BotanicalPlantImplToJson(
  _$BotanicalPlantImpl instance,
) => <String, dynamic>{
  'slug': instance.slug,
  'scientific_name': instance.scientificName,
  'common_name': instance.commonName,
  'family': instance.family,
  'name_wolof': instance.nameWolof,
  'name_pulaar': instance.namePulaar,
  'category': instance.category,
  'region': instance.region,
  'description': instance.description,
  'habitat': instance.habitat,
  'benefits': instance.benefits,
  'traditional_usages': instance.traditionalUsages,
  'precautions': instance.precautions,
  'safety_established': instance.safetyEstablished,
  'preparations': instance.preparations,
  'sources': instance.sources,
  'reviewed_at': instance.reviewedAt?.toIso8601String(),
  'next_revision_date': instance.nextRevisionDate?.toIso8601String(),
  'published_at': instance.publishedAt?.toIso8601String(),
};
