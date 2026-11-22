// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferences_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PreferencesImpl _$$PreferencesImplFromJson(Map<String, dynamic> json) =>
    _$PreferencesImpl(
      language: json['language'] as String,
      currency: json['currency'] as String,
      unitsProfile: json['units_profile'] as String,
      dateFormat: json['date_format'] as String,
      healthTrackingConsent: json['health_tracking_consent'] as bool? ?? false,
    );

Map<String, dynamic> _$$PreferencesImplToJson(_$PreferencesImpl instance) =>
    <String, dynamic>{
      'language': instance.language,
      'currency': instance.currency,
      'units_profile': instance.unitsProfile,
      'date_format': instance.dateFormat,
      'health_tracking_consent': instance.healthTrackingConsent,
    };
