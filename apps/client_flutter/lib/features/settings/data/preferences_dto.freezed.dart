// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'preferences_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Preferences _$PreferencesFromJson(Map<String, dynamic> json) {
  return _Preferences.fromJson(json);
}

/// @nodoc
mixin _$Preferences {
  String get language => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  @JsonKey(name: 'units_profile')
  String get unitsProfile => throw _privateConstructorUsedError;
  @JsonKey(name: 'date_format')
  String get dateFormat => throw _privateConstructorUsedError;
  @JsonKey(name: 'health_tracking_consent')
  bool get healthTrackingConsent => throw _privateConstructorUsedError;

  /// Serializes this Preferences to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Preferences
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PreferencesCopyWith<Preferences> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PreferencesCopyWith<$Res> {
  factory $PreferencesCopyWith(
    Preferences value,
    $Res Function(Preferences) then,
  ) = _$PreferencesCopyWithImpl<$Res, Preferences>;
  @useResult
  $Res call({
    String language,
    String currency,
    @JsonKey(name: 'units_profile') String unitsProfile,
    @JsonKey(name: 'date_format') String dateFormat,
    @JsonKey(name: 'health_tracking_consent') bool healthTrackingConsent,
  });
}

/// @nodoc
class _$PreferencesCopyWithImpl<$Res, $Val extends Preferences>
    implements $PreferencesCopyWith<$Res> {
  _$PreferencesCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Preferences
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? language = null,
    Object? currency = null,
    Object? unitsProfile = null,
    Object? dateFormat = null,
    Object? healthTrackingConsent = null,
  }) {
    return _then(
      _value.copyWith(
            language: null == language
                ? _value.language
                : language // ignore: cast_nullable_to_non_nullable
                      as String,
            currency: null == currency
                ? _value.currency
                : currency // ignore: cast_nullable_to_non_nullable
                      as String,
            unitsProfile: null == unitsProfile
                ? _value.unitsProfile
                : unitsProfile // ignore: cast_nullable_to_non_nullable
                      as String,
            dateFormat: null == dateFormat
                ? _value.dateFormat
                : dateFormat // ignore: cast_nullable_to_non_nullable
                      as String,
            healthTrackingConsent: null == healthTrackingConsent
                ? _value.healthTrackingConsent
                : healthTrackingConsent // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PreferencesImplCopyWith<$Res>
    implements $PreferencesCopyWith<$Res> {
  factory _$$PreferencesImplCopyWith(
    _$PreferencesImpl value,
    $Res Function(_$PreferencesImpl) then,
  ) = __$$PreferencesImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String language,
    String currency,
    @JsonKey(name: 'units_profile') String unitsProfile,
    @JsonKey(name: 'date_format') String dateFormat,
    @JsonKey(name: 'health_tracking_consent') bool healthTrackingConsent,
  });
}

/// @nodoc
class __$$PreferencesImplCopyWithImpl<$Res>
    extends _$PreferencesCopyWithImpl<$Res, _$PreferencesImpl>
    implements _$$PreferencesImplCopyWith<$Res> {
  __$$PreferencesImplCopyWithImpl(
    _$PreferencesImpl _value,
    $Res Function(_$PreferencesImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Preferences
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? language = null,
    Object? currency = null,
    Object? unitsProfile = null,
    Object? dateFormat = null,
    Object? healthTrackingConsent = null,
  }) {
    return _then(
      _$PreferencesImpl(
        language: null == language
            ? _value.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        currency: null == currency
            ? _value.currency
            : currency // ignore: cast_nullable_to_non_nullable
                  as String,
        unitsProfile: null == unitsProfile
            ? _value.unitsProfile
            : unitsProfile // ignore: cast_nullable_to_non_nullable
                  as String,
        dateFormat: null == dateFormat
            ? _value.dateFormat
            : dateFormat // ignore: cast_nullable_to_non_nullable
                  as String,
        healthTrackingConsent: null == healthTrackingConsent
            ? _value.healthTrackingConsent
            : healthTrackingConsent // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PreferencesImpl implements _Preferences {
  const _$PreferencesImpl({
    required this.language,
    required this.currency,
    @JsonKey(name: 'units_profile') required this.unitsProfile,
    @JsonKey(name: 'date_format') required this.dateFormat,
    @JsonKey(name: 'health_tracking_consent')
    this.healthTrackingConsent = false,
  });

  factory _$PreferencesImpl.fromJson(Map<String, dynamic> json) =>
      _$$PreferencesImplFromJson(json);

  @override
  final String language;
  @override
  final String currency;
  @override
  @JsonKey(name: 'units_profile')
  final String unitsProfile;
  @override
  @JsonKey(name: 'date_format')
  final String dateFormat;
  @override
  @JsonKey(name: 'health_tracking_consent')
  final bool healthTrackingConsent;

  @override
  String toString() {
    return 'Preferences(language: $language, currency: $currency, unitsProfile: $unitsProfile, dateFormat: $dateFormat, healthTrackingConsent: $healthTrackingConsent)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PreferencesImpl &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.unitsProfile, unitsProfile) ||
                other.unitsProfile == unitsProfile) &&
            (identical(other.dateFormat, dateFormat) ||
                other.dateFormat == dateFormat) &&
            (identical(other.healthTrackingConsent, healthTrackingConsent) ||
                other.healthTrackingConsent == healthTrackingConsent));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    language,
    currency,
    unitsProfile,
    dateFormat,
    healthTrackingConsent,
  );

  /// Create a copy of Preferences
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PreferencesImplCopyWith<_$PreferencesImpl> get copyWith =>
      __$$PreferencesImplCopyWithImpl<_$PreferencesImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PreferencesImplToJson(this);
  }
}

abstract class _Preferences implements Preferences {
  const factory _Preferences({
    required final String language,
    required final String currency,
    @JsonKey(name: 'units_profile') required final String unitsProfile,
    @JsonKey(name: 'date_format') required final String dateFormat,
    @JsonKey(name: 'health_tracking_consent') final bool healthTrackingConsent,
  }) = _$PreferencesImpl;

  factory _Preferences.fromJson(Map<String, dynamic> json) =
      _$PreferencesImpl.fromJson;

  @override
  String get language;
  @override
  String get currency;
  @override
  @JsonKey(name: 'units_profile')
  String get unitsProfile;
  @override
  @JsonKey(name: 'date_format')
  String get dateFormat;
  @override
  @JsonKey(name: 'health_tracking_consent')
  bool get healthTrackingConsent;

  /// Create a copy of Preferences
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PreferencesImplCopyWith<_$PreferencesImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
