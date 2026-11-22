import 'package:freezed_annotation/freezed_annotation.dart';

part 'botany_dto.freezed.dart';
part 'botany_dto.g.dart';

@freezed
class BotanicalSource with _$BotanicalSource {
  const factory BotanicalSource({
    required String id,
    required String title,
    required String publisher,
    String? url,
    required String kind,
  }) = _BotanicalSource;

  factory BotanicalSource.fromJson(Map<String, dynamic> json) =>
      _$BotanicalSourceFromJson(json);
}

@freezed
class PlantBenefit with _$PlantBenefit {
  const factory PlantBenefit({
    required String label,
    required String level,
  }) = _PlantBenefit;

  factory PlantBenefit.fromJson(Map<String, dynamic> json) =>
      _$PlantBenefitFromJson(json);
}

@freezed
class PlantPreparation with _$PlantPreparation {
  const factory PlantPreparation({
    required String name,
    required String kind,
    @Default(<String>[]) List<String> ingredients,
    @Default(<String>[]) List<String> steps,
  }) = _PlantPreparation;

  factory PlantPreparation.fromJson(Map<String, dynamic> json) =>
      _$PlantPreparationFromJson(json);
}

@freezed
class BotanicalPlant with _$BotanicalPlant {
  const factory BotanicalPlant({
    required String slug,
    @JsonKey(name: 'scientific_name') required String scientificName,
    @JsonKey(name: 'common_name') String? commonName,
    String? family,
    @JsonKey(name: 'name_wolof') String? nameWolof,
    @JsonKey(name: 'name_pulaar') String? namePulaar,
    required String category,
    String? region,
    required String description,
    String? habitat,
    @Default(<PlantBenefit>[]) List<PlantBenefit> benefits,
    @JsonKey(name: 'traditional_usages')
    @Default(<String>[])
    List<String> traditionalUsages,
    @Default(<String>[]) List<String> precautions,
    @JsonKey(name: 'safety_established') @Default(false) bool safetyEstablished,
    @Default(<PlantPreparation>[]) List<PlantPreparation> preparations,
    @Default(<BotanicalSource>[]) List<BotanicalSource> sources,
    @JsonKey(name: 'reviewed_at') DateTime? reviewedAt,
    @JsonKey(name: 'next_revision_date') DateTime? nextRevisionDate,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
  }) = _BotanicalPlant;

  factory BotanicalPlant.fromJson(Map<String, dynamic> json) =>
      _$BotanicalPlantFromJson(json);
}
