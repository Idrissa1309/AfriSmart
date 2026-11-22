import 'package:freezed_annotation/freezed_annotation.dart';

part 'health_dto.freezed.dart';
part 'health_dto.g.dart';

@freezed
class HealthSource with _$HealthSource {
  const factory HealthSource({
    required String id,
    required String title,
    required String publisher,
    String? url,
    required String kind,
  }) = _HealthSource;

  factory HealthSource.fromJson(Map<String, dynamic> json) =>
      _$HealthSourceFromJson(json);
}

@freezed
class HealthDisease with _$HealthDisease {
  const factory HealthDisease({
    required String slug,
    required String title,
    required String category,
    required String summary,
    @Default(<String>[]) List<String> symptoms,
    @JsonKey(name: 'warning_signs') @Default(<String>[]) List<String> warningSigns,
    @Default(<String>[]) List<String> prevention,
    String? nutrition,
    @Default(<HealthSource>[]) List<HealthSource> sources,
    @JsonKey(name: 'reviewed_at') DateTime? reviewedAt,
    @JsonKey(name: 'next_revision_date') DateTime? nextRevisionDate,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
  }) = _HealthDisease;

  factory HealthDisease.fromJson(Map<String, dynamic> json) =>
      _$HealthDiseaseFromJson(json);
}

@freezed
class EmergencyContact with _$EmergencyContact {
  const factory EmergencyContact({
    required String id,
    required String name,
    required String phone,
    required String category,
    String? region,
    String? description,
    @JsonKey(name: 'sort_order') required int sortOrder,
  }) = _EmergencyContact;

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      _$EmergencyContactFromJson(json);
}
