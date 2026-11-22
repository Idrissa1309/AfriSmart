import 'package:freezed_annotation/freezed_annotation.dart';

part 'preferences_dto.freezed.dart';
part 'preferences_dto.g.dart';

@freezed
class Preferences with _$Preferences {
  const factory Preferences({
    required String language,
    required String currency,
    @JsonKey(name: 'units_profile') required String unitsProfile,
    @JsonKey(name: 'date_format') required String dateFormat,
    @JsonKey(name: 'health_tracking_consent')
    @Default(false)
    bool healthTrackingConsent,
  }) = _Preferences;

  factory Preferences.fromJson(Map<String, dynamic> json) =>
      _$PreferencesFromJson(json);
}
