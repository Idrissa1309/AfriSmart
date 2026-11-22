// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'agri_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Farm _$FarmFromJson(Map<String, dynamic> json) {
  return _Farm.fromJson(json);
}

/// @nodoc
mixin _$Farm {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get region => throw _privateConstructorUsedError;
  String? get department => throw _privateConstructorUsedError;
  String? get locality => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_area_ha')
  double? get totalAreaHa => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this Farm to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Farm
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FarmCopyWith<Farm> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FarmCopyWith<$Res> {
  factory $FarmCopyWith(Farm value, $Res Function(Farm) then) =
      _$FarmCopyWithImpl<$Res, Farm>;
  @useResult
  $Res call({
    String id,
    String name,
    String? description,
    String? region,
    String? department,
    String? locality,
    @JsonKey(name: 'total_area_ha') double? totalAreaHa,
    String currency,
    DateTime createdAt,
  });
}

/// @nodoc
class _$FarmCopyWithImpl<$Res, $Val extends Farm>
    implements $FarmCopyWith<$Res> {
  _$FarmCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Farm
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? region = freezed,
    Object? department = freezed,
    Object? locality = freezed,
    Object? totalAreaHa = freezed,
    Object? currency = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            region: freezed == region
                ? _value.region
                : region // ignore: cast_nullable_to_non_nullable
                      as String?,
            department: freezed == department
                ? _value.department
                : department // ignore: cast_nullable_to_non_nullable
                      as String?,
            locality: freezed == locality
                ? _value.locality
                : locality // ignore: cast_nullable_to_non_nullable
                      as String?,
            totalAreaHa: freezed == totalAreaHa
                ? _value.totalAreaHa
                : totalAreaHa // ignore: cast_nullable_to_non_nullable
                      as double?,
            currency: null == currency
                ? _value.currency
                : currency // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FarmImplCopyWith<$Res> implements $FarmCopyWith<$Res> {
  factory _$$FarmImplCopyWith(
    _$FarmImpl value,
    $Res Function(_$FarmImpl) then,
  ) = __$$FarmImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String? description,
    String? region,
    String? department,
    String? locality,
    @JsonKey(name: 'total_area_ha') double? totalAreaHa,
    String currency,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$FarmImplCopyWithImpl<$Res>
    extends _$FarmCopyWithImpl<$Res, _$FarmImpl>
    implements _$$FarmImplCopyWith<$Res> {
  __$$FarmImplCopyWithImpl(_$FarmImpl _value, $Res Function(_$FarmImpl) _then)
    : super(_value, _then);

  /// Create a copy of Farm
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? region = freezed,
    Object? department = freezed,
    Object? locality = freezed,
    Object? totalAreaHa = freezed,
    Object? currency = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$FarmImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        region: freezed == region
            ? _value.region
            : region // ignore: cast_nullable_to_non_nullable
                  as String?,
        department: freezed == department
            ? _value.department
            : department // ignore: cast_nullable_to_non_nullable
                  as String?,
        locality: freezed == locality
            ? _value.locality
            : locality // ignore: cast_nullable_to_non_nullable
                  as String?,
        totalAreaHa: freezed == totalAreaHa
            ? _value.totalAreaHa
            : totalAreaHa // ignore: cast_nullable_to_non_nullable
                  as double?,
        currency: null == currency
            ? _value.currency
            : currency // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$FarmImpl implements _Farm {
  const _$FarmImpl({
    required this.id,
    required this.name,
    this.description,
    this.region,
    this.department,
    this.locality,
    @JsonKey(name: 'total_area_ha') this.totalAreaHa,
    required this.currency,
    required this.createdAt,
  });

  factory _$FarmImpl.fromJson(Map<String, dynamic> json) =>
      _$$FarmImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String? description;
  @override
  final String? region;
  @override
  final String? department;
  @override
  final String? locality;
  @override
  @JsonKey(name: 'total_area_ha')
  final double? totalAreaHa;
  @override
  final String currency;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'Farm(id: $id, name: $name, description: $description, region: $region, department: $department, locality: $locality, totalAreaHa: $totalAreaHa, currency: $currency, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FarmImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.region, region) || other.region == region) &&
            (identical(other.department, department) ||
                other.department == department) &&
            (identical(other.locality, locality) ||
                other.locality == locality) &&
            (identical(other.totalAreaHa, totalAreaHa) ||
                other.totalAreaHa == totalAreaHa) &&
            (identical(other.currency, currency) ||
                other.currency == currency) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    description,
    region,
    department,
    locality,
    totalAreaHa,
    currency,
    createdAt,
  );

  /// Create a copy of Farm
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FarmImplCopyWith<_$FarmImpl> get copyWith =>
      __$$FarmImplCopyWithImpl<_$FarmImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FarmImplToJson(this);
  }
}

abstract class _Farm implements Farm {
  const factory _Farm({
    required final String id,
    required final String name,
    final String? description,
    final String? region,
    final String? department,
    final String? locality,
    @JsonKey(name: 'total_area_ha') final double? totalAreaHa,
    required final String currency,
    required final DateTime createdAt,
  }) = _$FarmImpl;

  factory _Farm.fromJson(Map<String, dynamic> json) = _$FarmImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String? get description;
  @override
  String? get region;
  @override
  String? get department;
  @override
  String? get locality;
  @override
  @JsonKey(name: 'total_area_ha')
  double? get totalAreaHa;
  @override
  String get currency;
  @override
  DateTime get createdAt;

  /// Create a copy of Farm
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FarmImplCopyWith<_$FarmImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Parcel _$ParcelFromJson(Map<String, dynamic> json) {
  return _Parcel.fromJson(json);
}

/// @nodoc
mixin _$Parcel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'farm_id')
  String get farmId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  @JsonKey(name: 'area_ha')
  double? get areaHa => throw _privateConstructorUsedError;
  @JsonKey(name: 'soil_type')
  String? get soilType => throw _privateConstructorUsedError;
  String? get location => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;

  /// Serializes this Parcel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Parcel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ParcelCopyWith<Parcel> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ParcelCopyWith<$Res> {
  factory $ParcelCopyWith(Parcel value, $Res Function(Parcel) then) =
      _$ParcelCopyWithImpl<$Res, Parcel>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    String name,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'soil_type') String? soilType,
    String? location,
    String? notes,
  });
}

/// @nodoc
class _$ParcelCopyWithImpl<$Res, $Val extends Parcel>
    implements $ParcelCopyWith<$Res> {
  _$ParcelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Parcel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? name = null,
    Object? areaHa = freezed,
    Object? soilType = freezed,
    Object? location = freezed,
    Object? notes = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            farmId: null == farmId
                ? _value.farmId
                : farmId // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            areaHa: freezed == areaHa
                ? _value.areaHa
                : areaHa // ignore: cast_nullable_to_non_nullable
                      as double?,
            soilType: freezed == soilType
                ? _value.soilType
                : soilType // ignore: cast_nullable_to_non_nullable
                      as String?,
            location: freezed == location
                ? _value.location
                : location // ignore: cast_nullable_to_non_nullable
                      as String?,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ParcelImplCopyWith<$Res> implements $ParcelCopyWith<$Res> {
  factory _$$ParcelImplCopyWith(
    _$ParcelImpl value,
    $Res Function(_$ParcelImpl) then,
  ) = __$$ParcelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    String name,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'soil_type') String? soilType,
    String? location,
    String? notes,
  });
}

/// @nodoc
class __$$ParcelImplCopyWithImpl<$Res>
    extends _$ParcelCopyWithImpl<$Res, _$ParcelImpl>
    implements _$$ParcelImplCopyWith<$Res> {
  __$$ParcelImplCopyWithImpl(
    _$ParcelImpl _value,
    $Res Function(_$ParcelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Parcel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? name = null,
    Object? areaHa = freezed,
    Object? soilType = freezed,
    Object? location = freezed,
    Object? notes = freezed,
  }) {
    return _then(
      _$ParcelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        farmId: null == farmId
            ? _value.farmId
            : farmId // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        areaHa: freezed == areaHa
            ? _value.areaHa
            : areaHa // ignore: cast_nullable_to_non_nullable
                  as double?,
        soilType: freezed == soilType
            ? _value.soilType
            : soilType // ignore: cast_nullable_to_non_nullable
                  as String?,
        location: freezed == location
            ? _value.location
            : location // ignore: cast_nullable_to_non_nullable
                  as String?,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ParcelImpl implements _Parcel {
  const _$ParcelImpl({
    required this.id,
    @JsonKey(name: 'farm_id') required this.farmId,
    required this.name,
    @JsonKey(name: 'area_ha') this.areaHa,
    @JsonKey(name: 'soil_type') this.soilType,
    this.location,
    this.notes,
  });

  factory _$ParcelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ParcelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'farm_id')
  final String farmId;
  @override
  final String name;
  @override
  @JsonKey(name: 'area_ha')
  final double? areaHa;
  @override
  @JsonKey(name: 'soil_type')
  final String? soilType;
  @override
  final String? location;
  @override
  final String? notes;

  @override
  String toString() {
    return 'Parcel(id: $id, farmId: $farmId, name: $name, areaHa: $areaHa, soilType: $soilType, location: $location, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ParcelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.farmId, farmId) || other.farmId == farmId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.areaHa, areaHa) || other.areaHa == areaHa) &&
            (identical(other.soilType, soilType) ||
                other.soilType == soilType) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    farmId,
    name,
    areaHa,
    soilType,
    location,
    notes,
  );

  /// Create a copy of Parcel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ParcelImplCopyWith<_$ParcelImpl> get copyWith =>
      __$$ParcelImplCopyWithImpl<_$ParcelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ParcelImplToJson(this);
  }
}

abstract class _Parcel implements Parcel {
  const factory _Parcel({
    required final String id,
    @JsonKey(name: 'farm_id') required final String farmId,
    required final String name,
    @JsonKey(name: 'area_ha') final double? areaHa,
    @JsonKey(name: 'soil_type') final String? soilType,
    final String? location,
    final String? notes,
  }) = _$ParcelImpl;

  factory _Parcel.fromJson(Map<String, dynamic> json) = _$ParcelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'farm_id')
  String get farmId;
  @override
  String get name;
  @override
  @JsonKey(name: 'area_ha')
  double? get areaHa;
  @override
  @JsonKey(name: 'soil_type')
  String? get soilType;
  @override
  String? get location;
  @override
  String? get notes;

  /// Create a copy of Parcel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ParcelImplCopyWith<_$ParcelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Campaign _$CampaignFromJson(Map<String, dynamic> json) {
  return _Campaign.fromJson(json);
}

/// @nodoc
mixin _$Campaign {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'farm_id')
  String get farmId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get season => throw _privateConstructorUsedError;
  @JsonKey(name: 'start_date')
  DateTime? get startDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'end_date')
  DateTime? get endDate => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;

  /// Serializes this Campaign to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CampaignCopyWith<Campaign> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CampaignCopyWith<$Res> {
  factory $CampaignCopyWith(Campaign value, $Res Function(Campaign) then) =
      _$CampaignCopyWithImpl<$Res, Campaign>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    String name,
    String? season,
    @JsonKey(name: 'start_date') DateTime? startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    String status,
    String? notes,
  });
}

/// @nodoc
class _$CampaignCopyWithImpl<$Res, $Val extends Campaign>
    implements $CampaignCopyWith<$Res> {
  _$CampaignCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? name = null,
    Object? season = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? status = null,
    Object? notes = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            farmId: null == farmId
                ? _value.farmId
                : farmId // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            season: freezed == season
                ? _value.season
                : season // ignore: cast_nullable_to_non_nullable
                      as String?,
            startDate: freezed == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            endDate: freezed == endDate
                ? _value.endDate
                : endDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CampaignImplCopyWith<$Res>
    implements $CampaignCopyWith<$Res> {
  factory _$$CampaignImplCopyWith(
    _$CampaignImpl value,
    $Res Function(_$CampaignImpl) then,
  ) = __$$CampaignImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    String name,
    String? season,
    @JsonKey(name: 'start_date') DateTime? startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    String status,
    String? notes,
  });
}

/// @nodoc
class __$$CampaignImplCopyWithImpl<$Res>
    extends _$CampaignCopyWithImpl<$Res, _$CampaignImpl>
    implements _$$CampaignImplCopyWith<$Res> {
  __$$CampaignImplCopyWithImpl(
    _$CampaignImpl _value,
    $Res Function(_$CampaignImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? name = null,
    Object? season = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? status = null,
    Object? notes = freezed,
  }) {
    return _then(
      _$CampaignImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        farmId: null == farmId
            ? _value.farmId
            : farmId // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        season: freezed == season
            ? _value.season
            : season // ignore: cast_nullable_to_non_nullable
                  as String?,
        startDate: freezed == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        endDate: freezed == endDate
            ? _value.endDate
            : endDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CampaignImpl implements _Campaign {
  const _$CampaignImpl({
    required this.id,
    @JsonKey(name: 'farm_id') required this.farmId,
    required this.name,
    this.season,
    @JsonKey(name: 'start_date') this.startDate,
    @JsonKey(name: 'end_date') this.endDate,
    required this.status,
    this.notes,
  });

  factory _$CampaignImpl.fromJson(Map<String, dynamic> json) =>
      _$$CampaignImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'farm_id')
  final String farmId;
  @override
  final String name;
  @override
  final String? season;
  @override
  @JsonKey(name: 'start_date')
  final DateTime? startDate;
  @override
  @JsonKey(name: 'end_date')
  final DateTime? endDate;
  @override
  final String status;
  @override
  final String? notes;

  @override
  String toString() {
    return 'Campaign(id: $id, farmId: $farmId, name: $name, season: $season, startDate: $startDate, endDate: $endDate, status: $status, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CampaignImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.farmId, farmId) || other.farmId == farmId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.season, season) || other.season == season) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    farmId,
    name,
    season,
    startDate,
    endDate,
    status,
    notes,
  );

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CampaignImplCopyWith<_$CampaignImpl> get copyWith =>
      __$$CampaignImplCopyWithImpl<_$CampaignImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CampaignImplToJson(this);
  }
}

abstract class _Campaign implements Campaign {
  const factory _Campaign({
    required final String id,
    @JsonKey(name: 'farm_id') required final String farmId,
    required final String name,
    final String? season,
    @JsonKey(name: 'start_date') final DateTime? startDate,
    @JsonKey(name: 'end_date') final DateTime? endDate,
    required final String status,
    final String? notes,
  }) = _$CampaignImpl;

  factory _Campaign.fromJson(Map<String, dynamic> json) =
      _$CampaignImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'farm_id')
  String get farmId;
  @override
  String get name;
  @override
  String? get season;
  @override
  @JsonKey(name: 'start_date')
  DateTime? get startDate;
  @override
  @JsonKey(name: 'end_date')
  DateTime? get endDate;
  @override
  String get status;
  @override
  String? get notes;

  /// Create a copy of Campaign
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CampaignImplCopyWith<_$CampaignImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Planting _$PlantingFromJson(Map<String, dynamic> json) {
  return _Planting.fromJson(json);
}

/// @nodoc
mixin _$Planting {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'campaign_id')
  String get campaignId => throw _privateConstructorUsedError;
  @JsonKey(name: 'parcel_id')
  String? get parcelId => throw _privateConstructorUsedError;
  @JsonKey(name: 'crop_name')
  String get cropName => throw _privateConstructorUsedError;
  String? get variety => throw _privateConstructorUsedError;
  @JsonKey(name: 'area_ha')
  double? get areaHa => throw _privateConstructorUsedError;
  @JsonKey(name: 'sowing_date')
  DateTime? get sowingDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'expected_harvest_date')
  DateTime? get expectedHarvestDate => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;

  /// Serializes this Planting to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Planting
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PlantingCopyWith<Planting> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlantingCopyWith<$Res> {
  factory $PlantingCopyWith(Planting value, $Res Function(Planting) then) =
      _$PlantingCopyWithImpl<$Res, Planting>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'campaign_id') String campaignId,
    @JsonKey(name: 'parcel_id') String? parcelId,
    @JsonKey(name: 'crop_name') String cropName,
    String? variety,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'sowing_date') DateTime? sowingDate,
    @JsonKey(name: 'expected_harvest_date') DateTime? expectedHarvestDate,
    String status,
    String? notes,
  });
}

/// @nodoc
class _$PlantingCopyWithImpl<$Res, $Val extends Planting>
    implements $PlantingCopyWith<$Res> {
  _$PlantingCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Planting
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? campaignId = null,
    Object? parcelId = freezed,
    Object? cropName = null,
    Object? variety = freezed,
    Object? areaHa = freezed,
    Object? sowingDate = freezed,
    Object? expectedHarvestDate = freezed,
    Object? status = null,
    Object? notes = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            campaignId: null == campaignId
                ? _value.campaignId
                : campaignId // ignore: cast_nullable_to_non_nullable
                      as String,
            parcelId: freezed == parcelId
                ? _value.parcelId
                : parcelId // ignore: cast_nullable_to_non_nullable
                      as String?,
            cropName: null == cropName
                ? _value.cropName
                : cropName // ignore: cast_nullable_to_non_nullable
                      as String,
            variety: freezed == variety
                ? _value.variety
                : variety // ignore: cast_nullable_to_non_nullable
                      as String?,
            areaHa: freezed == areaHa
                ? _value.areaHa
                : areaHa // ignore: cast_nullable_to_non_nullable
                      as double?,
            sowingDate: freezed == sowingDate
                ? _value.sowingDate
                : sowingDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            expectedHarvestDate: freezed == expectedHarvestDate
                ? _value.expectedHarvestDate
                : expectedHarvestDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PlantingImplCopyWith<$Res>
    implements $PlantingCopyWith<$Res> {
  factory _$$PlantingImplCopyWith(
    _$PlantingImpl value,
    $Res Function(_$PlantingImpl) then,
  ) = __$$PlantingImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'campaign_id') String campaignId,
    @JsonKey(name: 'parcel_id') String? parcelId,
    @JsonKey(name: 'crop_name') String cropName,
    String? variety,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'sowing_date') DateTime? sowingDate,
    @JsonKey(name: 'expected_harvest_date') DateTime? expectedHarvestDate,
    String status,
    String? notes,
  });
}

/// @nodoc
class __$$PlantingImplCopyWithImpl<$Res>
    extends _$PlantingCopyWithImpl<$Res, _$PlantingImpl>
    implements _$$PlantingImplCopyWith<$Res> {
  __$$PlantingImplCopyWithImpl(
    _$PlantingImpl _value,
    $Res Function(_$PlantingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Planting
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? campaignId = null,
    Object? parcelId = freezed,
    Object? cropName = null,
    Object? variety = freezed,
    Object? areaHa = freezed,
    Object? sowingDate = freezed,
    Object? expectedHarvestDate = freezed,
    Object? status = null,
    Object? notes = freezed,
  }) {
    return _then(
      _$PlantingImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        campaignId: null == campaignId
            ? _value.campaignId
            : campaignId // ignore: cast_nullable_to_non_nullable
                  as String,
        parcelId: freezed == parcelId
            ? _value.parcelId
            : parcelId // ignore: cast_nullable_to_non_nullable
                  as String?,
        cropName: null == cropName
            ? _value.cropName
            : cropName // ignore: cast_nullable_to_non_nullable
                  as String,
        variety: freezed == variety
            ? _value.variety
            : variety // ignore: cast_nullable_to_non_nullable
                  as String?,
        areaHa: freezed == areaHa
            ? _value.areaHa
            : areaHa // ignore: cast_nullable_to_non_nullable
                  as double?,
        sowingDate: freezed == sowingDate
            ? _value.sowingDate
            : sowingDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        expectedHarvestDate: freezed == expectedHarvestDate
            ? _value.expectedHarvestDate
            : expectedHarvestDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PlantingImpl implements _Planting {
  const _$PlantingImpl({
    required this.id,
    @JsonKey(name: 'campaign_id') required this.campaignId,
    @JsonKey(name: 'parcel_id') this.parcelId,
    @JsonKey(name: 'crop_name') required this.cropName,
    this.variety,
    @JsonKey(name: 'area_ha') this.areaHa,
    @JsonKey(name: 'sowing_date') this.sowingDate,
    @JsonKey(name: 'expected_harvest_date') this.expectedHarvestDate,
    required this.status,
    this.notes,
  });

  factory _$PlantingImpl.fromJson(Map<String, dynamic> json) =>
      _$$PlantingImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'campaign_id')
  final String campaignId;
  @override
  @JsonKey(name: 'parcel_id')
  final String? parcelId;
  @override
  @JsonKey(name: 'crop_name')
  final String cropName;
  @override
  final String? variety;
  @override
  @JsonKey(name: 'area_ha')
  final double? areaHa;
  @override
  @JsonKey(name: 'sowing_date')
  final DateTime? sowingDate;
  @override
  @JsonKey(name: 'expected_harvest_date')
  final DateTime? expectedHarvestDate;
  @override
  final String status;
  @override
  final String? notes;

  @override
  String toString() {
    return 'Planting(id: $id, campaignId: $campaignId, parcelId: $parcelId, cropName: $cropName, variety: $variety, areaHa: $areaHa, sowingDate: $sowingDate, expectedHarvestDate: $expectedHarvestDate, status: $status, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlantingImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.campaignId, campaignId) ||
                other.campaignId == campaignId) &&
            (identical(other.parcelId, parcelId) ||
                other.parcelId == parcelId) &&
            (identical(other.cropName, cropName) ||
                other.cropName == cropName) &&
            (identical(other.variety, variety) || other.variety == variety) &&
            (identical(other.areaHa, areaHa) || other.areaHa == areaHa) &&
            (identical(other.sowingDate, sowingDate) ||
                other.sowingDate == sowingDate) &&
            (identical(other.expectedHarvestDate, expectedHarvestDate) ||
                other.expectedHarvestDate == expectedHarvestDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    campaignId,
    parcelId,
    cropName,
    variety,
    areaHa,
    sowingDate,
    expectedHarvestDate,
    status,
    notes,
  );

  /// Create a copy of Planting
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlantingImplCopyWith<_$PlantingImpl> get copyWith =>
      __$$PlantingImplCopyWithImpl<_$PlantingImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PlantingImplToJson(this);
  }
}

abstract class _Planting implements Planting {
  const factory _Planting({
    required final String id,
    @JsonKey(name: 'campaign_id') required final String campaignId,
    @JsonKey(name: 'parcel_id') final String? parcelId,
    @JsonKey(name: 'crop_name') required final String cropName,
    final String? variety,
    @JsonKey(name: 'area_ha') final double? areaHa,
    @JsonKey(name: 'sowing_date') final DateTime? sowingDate,
    @JsonKey(name: 'expected_harvest_date') final DateTime? expectedHarvestDate,
    required final String status,
    final String? notes,
  }) = _$PlantingImpl;

  factory _Planting.fromJson(Map<String, dynamic> json) =
      _$PlantingImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'campaign_id')
  String get campaignId;
  @override
  @JsonKey(name: 'parcel_id')
  String? get parcelId;
  @override
  @JsonKey(name: 'crop_name')
  String get cropName;
  @override
  String? get variety;
  @override
  @JsonKey(name: 'area_ha')
  double? get areaHa;
  @override
  @JsonKey(name: 'sowing_date')
  DateTime? get sowingDate;
  @override
  @JsonKey(name: 'expected_harvest_date')
  DateTime? get expectedHarvestDate;
  @override
  String get status;
  @override
  String? get notes;

  /// Create a copy of Planting
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlantingImplCopyWith<_$PlantingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Activity _$ActivityFromJson(Map<String, dynamic> json) {
  return _Activity.fromJson(json);
}

/// @nodoc
mixin _$Activity {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'planting_id')
  String get plantingId => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;

  /// Serializes this Activity to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Activity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ActivityCopyWith<Activity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ActivityCopyWith<$Res> {
  factory $ActivityCopyWith(Activity value, $Res Function(Activity) then) =
      _$ActivityCopyWithImpl<$Res, Activity>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'planting_id') String plantingId,
    String type,
    DateTime date,
    String? description,
  });
}

/// @nodoc
class _$ActivityCopyWithImpl<$Res, $Val extends Activity>
    implements $ActivityCopyWith<$Res> {
  _$ActivityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Activity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? plantingId = null,
    Object? type = null,
    Object? date = null,
    Object? description = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            plantingId: null == plantingId
                ? _value.plantingId
                : plantingId // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ActivityImplCopyWith<$Res>
    implements $ActivityCopyWith<$Res> {
  factory _$$ActivityImplCopyWith(
    _$ActivityImpl value,
    $Res Function(_$ActivityImpl) then,
  ) = __$$ActivityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'planting_id') String plantingId,
    String type,
    DateTime date,
    String? description,
  });
}

/// @nodoc
class __$$ActivityImplCopyWithImpl<$Res>
    extends _$ActivityCopyWithImpl<$Res, _$ActivityImpl>
    implements _$$ActivityImplCopyWith<$Res> {
  __$$ActivityImplCopyWithImpl(
    _$ActivityImpl _value,
    $Res Function(_$ActivityImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Activity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? plantingId = null,
    Object? type = null,
    Object? date = null,
    Object? description = freezed,
  }) {
    return _then(
      _$ActivityImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        plantingId: null == plantingId
            ? _value.plantingId
            : plantingId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ActivityImpl implements _Activity {
  const _$ActivityImpl({
    required this.id,
    @JsonKey(name: 'planting_id') required this.plantingId,
    required this.type,
    required this.date,
    this.description,
  });

  factory _$ActivityImpl.fromJson(Map<String, dynamic> json) =>
      _$$ActivityImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'planting_id')
  final String plantingId;
  @override
  final String type;
  @override
  final DateTime date;
  @override
  final String? description;

  @override
  String toString() {
    return 'Activity(id: $id, plantingId: $plantingId, type: $type, date: $date, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ActivityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.plantingId, plantingId) ||
                other.plantingId == plantingId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, plantingId, type, date, description);

  /// Create a copy of Activity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ActivityImplCopyWith<_$ActivityImpl> get copyWith =>
      __$$ActivityImplCopyWithImpl<_$ActivityImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ActivityImplToJson(this);
  }
}

abstract class _Activity implements Activity {
  const factory _Activity({
    required final String id,
    @JsonKey(name: 'planting_id') required final String plantingId,
    required final String type,
    required final DateTime date,
    final String? description,
  }) = _$ActivityImpl;

  factory _Activity.fromJson(Map<String, dynamic> json) =
      _$ActivityImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'planting_id')
  String get plantingId;
  @override
  String get type;
  @override
  DateTime get date;
  @override
  String? get description;

  /// Create a copy of Activity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ActivityImplCopyWith<_$ActivityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Harvest _$HarvestFromJson(Map<String, dynamic> json) {
  return _Harvest.fromJson(json);
}

/// @nodoc
mixin _$Harvest {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'planting_id')
  String get plantingId => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  double get quantity => throw _privateConstructorUsedError;
  String get unit => throw _privateConstructorUsedError;
  String get destination => throw _privateConstructorUsedError;
  @JsonKey(name: 'destination_detail')
  String? get destinationDetail => throw _privateConstructorUsedError;

  /// Serializes this Harvest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Harvest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HarvestCopyWith<Harvest> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HarvestCopyWith<$Res> {
  factory $HarvestCopyWith(Harvest value, $Res Function(Harvest) then) =
      _$HarvestCopyWithImpl<$Res, Harvest>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'planting_id') String plantingId,
    DateTime date,
    double quantity,
    String unit,
    String destination,
    @JsonKey(name: 'destination_detail') String? destinationDetail,
  });
}

/// @nodoc
class _$HarvestCopyWithImpl<$Res, $Val extends Harvest>
    implements $HarvestCopyWith<$Res> {
  _$HarvestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Harvest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? plantingId = null,
    Object? date = null,
    Object? quantity = null,
    Object? unit = null,
    Object? destination = null,
    Object? destinationDetail = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            plantingId: null == plantingId
                ? _value.plantingId
                : plantingId // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            quantity: null == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as double,
            unit: null == unit
                ? _value.unit
                : unit // ignore: cast_nullable_to_non_nullable
                      as String,
            destination: null == destination
                ? _value.destination
                : destination // ignore: cast_nullable_to_non_nullable
                      as String,
            destinationDetail: freezed == destinationDetail
                ? _value.destinationDetail
                : destinationDetail // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$HarvestImplCopyWith<$Res> implements $HarvestCopyWith<$Res> {
  factory _$$HarvestImplCopyWith(
    _$HarvestImpl value,
    $Res Function(_$HarvestImpl) then,
  ) = __$$HarvestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'planting_id') String plantingId,
    DateTime date,
    double quantity,
    String unit,
    String destination,
    @JsonKey(name: 'destination_detail') String? destinationDetail,
  });
}

/// @nodoc
class __$$HarvestImplCopyWithImpl<$Res>
    extends _$HarvestCopyWithImpl<$Res, _$HarvestImpl>
    implements _$$HarvestImplCopyWith<$Res> {
  __$$HarvestImplCopyWithImpl(
    _$HarvestImpl _value,
    $Res Function(_$HarvestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Harvest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? plantingId = null,
    Object? date = null,
    Object? quantity = null,
    Object? unit = null,
    Object? destination = null,
    Object? destinationDetail = freezed,
  }) {
    return _then(
      _$HarvestImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        plantingId: null == plantingId
            ? _value.plantingId
            : plantingId // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        quantity: null == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as double,
        unit: null == unit
            ? _value.unit
            : unit // ignore: cast_nullable_to_non_nullable
                  as String,
        destination: null == destination
            ? _value.destination
            : destination // ignore: cast_nullable_to_non_nullable
                  as String,
        destinationDetail: freezed == destinationDetail
            ? _value.destinationDetail
            : destinationDetail // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$HarvestImpl implements _Harvest {
  const _$HarvestImpl({
    required this.id,
    @JsonKey(name: 'planting_id') required this.plantingId,
    required this.date,
    required this.quantity,
    required this.unit,
    required this.destination,
    @JsonKey(name: 'destination_detail') this.destinationDetail,
  });

  factory _$HarvestImpl.fromJson(Map<String, dynamic> json) =>
      _$$HarvestImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'planting_id')
  final String plantingId;
  @override
  final DateTime date;
  @override
  final double quantity;
  @override
  final String unit;
  @override
  final String destination;
  @override
  @JsonKey(name: 'destination_detail')
  final String? destinationDetail;

  @override
  String toString() {
    return 'Harvest(id: $id, plantingId: $plantingId, date: $date, quantity: $quantity, unit: $unit, destination: $destination, destinationDetail: $destinationDetail)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HarvestImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.plantingId, plantingId) ||
                other.plantingId == plantingId) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.destination, destination) ||
                other.destination == destination) &&
            (identical(other.destinationDetail, destinationDetail) ||
                other.destinationDetail == destinationDetail));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    plantingId,
    date,
    quantity,
    unit,
    destination,
    destinationDetail,
  );

  /// Create a copy of Harvest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HarvestImplCopyWith<_$HarvestImpl> get copyWith =>
      __$$HarvestImplCopyWithImpl<_$HarvestImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HarvestImplToJson(this);
  }
}

abstract class _Harvest implements Harvest {
  const factory _Harvest({
    required final String id,
    @JsonKey(name: 'planting_id') required final String plantingId,
    required final DateTime date,
    required final double quantity,
    required final String unit,
    required final String destination,
    @JsonKey(name: 'destination_detail') final String? destinationDetail,
  }) = _$HarvestImpl;

  factory _Harvest.fromJson(Map<String, dynamic> json) = _$HarvestImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'planting_id')
  String get plantingId;
  @override
  DateTime get date;
  @override
  double get quantity;
  @override
  String get unit;
  @override
  String get destination;
  @override
  @JsonKey(name: 'destination_detail')
  String? get destinationDetail;

  /// Create a copy of Harvest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HarvestImplCopyWith<_$HarvestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Expense _$ExpenseFromJson(Map<String, dynamic> json) {
  return _Expense.fromJson(json);
}

/// @nodoc
mixin _$Expense {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'farm_id')
  String get farmId => throw _privateConstructorUsedError;
  @JsonKey(name: 'campaign_id')
  String? get campaignId => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;

  /// Serializes this Expense to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Expense
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ExpenseCopyWith<Expense> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExpenseCopyWith<$Res> {
  factory $ExpenseCopyWith(Expense value, $Res Function(Expense) then) =
      _$ExpenseCopyWithImpl<$Res, Expense>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    String category,
    double amount,
    DateTime date,
    String? description,
  });
}

/// @nodoc
class _$ExpenseCopyWithImpl<$Res, $Val extends Expense>
    implements $ExpenseCopyWith<$Res> {
  _$ExpenseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Expense
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? campaignId = freezed,
    Object? category = null,
    Object? amount = null,
    Object? date = null,
    Object? description = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            farmId: null == farmId
                ? _value.farmId
                : farmId // ignore: cast_nullable_to_non_nullable
                      as String,
            campaignId: freezed == campaignId
                ? _value.campaignId
                : campaignId // ignore: cast_nullable_to_non_nullable
                      as String?,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ExpenseImplCopyWith<$Res> implements $ExpenseCopyWith<$Res> {
  factory _$$ExpenseImplCopyWith(
    _$ExpenseImpl value,
    $Res Function(_$ExpenseImpl) then,
  ) = __$$ExpenseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    String category,
    double amount,
    DateTime date,
    String? description,
  });
}

/// @nodoc
class __$$ExpenseImplCopyWithImpl<$Res>
    extends _$ExpenseCopyWithImpl<$Res, _$ExpenseImpl>
    implements _$$ExpenseImplCopyWith<$Res> {
  __$$ExpenseImplCopyWithImpl(
    _$ExpenseImpl _value,
    $Res Function(_$ExpenseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Expense
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? campaignId = freezed,
    Object? category = null,
    Object? amount = null,
    Object? date = null,
    Object? description = freezed,
  }) {
    return _then(
      _$ExpenseImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        farmId: null == farmId
            ? _value.farmId
            : farmId // ignore: cast_nullable_to_non_nullable
                  as String,
        campaignId: freezed == campaignId
            ? _value.campaignId
            : campaignId // ignore: cast_nullable_to_non_nullable
                  as String?,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ExpenseImpl implements _Expense {
  const _$ExpenseImpl({
    required this.id,
    @JsonKey(name: 'farm_id') required this.farmId,
    @JsonKey(name: 'campaign_id') this.campaignId,
    required this.category,
    required this.amount,
    required this.date,
    this.description,
  });

  factory _$ExpenseImpl.fromJson(Map<String, dynamic> json) =>
      _$$ExpenseImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'farm_id')
  final String farmId;
  @override
  @JsonKey(name: 'campaign_id')
  final String? campaignId;
  @override
  final String category;
  @override
  final double amount;
  @override
  final DateTime date;
  @override
  final String? description;

  @override
  String toString() {
    return 'Expense(id: $id, farmId: $farmId, campaignId: $campaignId, category: $category, amount: $amount, date: $date, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExpenseImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.farmId, farmId) || other.farmId == farmId) &&
            (identical(other.campaignId, campaignId) ||
                other.campaignId == campaignId) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    farmId,
    campaignId,
    category,
    amount,
    date,
    description,
  );

  /// Create a copy of Expense
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ExpenseImplCopyWith<_$ExpenseImpl> get copyWith =>
      __$$ExpenseImplCopyWithImpl<_$ExpenseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ExpenseImplToJson(this);
  }
}

abstract class _Expense implements Expense {
  const factory _Expense({
    required final String id,
    @JsonKey(name: 'farm_id') required final String farmId,
    @JsonKey(name: 'campaign_id') final String? campaignId,
    required final String category,
    required final double amount,
    required final DateTime date,
    final String? description,
  }) = _$ExpenseImpl;

  factory _Expense.fromJson(Map<String, dynamic> json) = _$ExpenseImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'farm_id')
  String get farmId;
  @override
  @JsonKey(name: 'campaign_id')
  String? get campaignId;
  @override
  String get category;
  @override
  double get amount;
  @override
  DateTime get date;
  @override
  String? get description;

  /// Create a copy of Expense
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ExpenseImplCopyWith<_$ExpenseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Revenue _$RevenueFromJson(Map<String, dynamic> json) {
  return _Revenue.fromJson(json);
}

/// @nodoc
mixin _$Revenue {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'farm_id')
  String get farmId => throw _privateConstructorUsedError;
  @JsonKey(name: 'campaign_id')
  String? get campaignId => throw _privateConstructorUsedError;
  String? get source => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;

  /// Serializes this Revenue to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Revenue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RevenueCopyWith<Revenue> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RevenueCopyWith<$Res> {
  factory $RevenueCopyWith(Revenue value, $Res Function(Revenue) then) =
      _$RevenueCopyWithImpl<$Res, Revenue>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    String? source,
    double amount,
    DateTime date,
    String? description,
  });
}

/// @nodoc
class _$RevenueCopyWithImpl<$Res, $Val extends Revenue>
    implements $RevenueCopyWith<$Res> {
  _$RevenueCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Revenue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? campaignId = freezed,
    Object? source = freezed,
    Object? amount = null,
    Object? date = null,
    Object? description = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            farmId: null == farmId
                ? _value.farmId
                : farmId // ignore: cast_nullable_to_non_nullable
                      as String,
            campaignId: freezed == campaignId
                ? _value.campaignId
                : campaignId // ignore: cast_nullable_to_non_nullable
                      as String?,
            source: freezed == source
                ? _value.source
                : source // ignore: cast_nullable_to_non_nullable
                      as String?,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RevenueImplCopyWith<$Res> implements $RevenueCopyWith<$Res> {
  factory _$$RevenueImplCopyWith(
    _$RevenueImpl value,
    $Res Function(_$RevenueImpl) then,
  ) = __$$RevenueImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    String? source,
    double amount,
    DateTime date,
    String? description,
  });
}

/// @nodoc
class __$$RevenueImplCopyWithImpl<$Res>
    extends _$RevenueCopyWithImpl<$Res, _$RevenueImpl>
    implements _$$RevenueImplCopyWith<$Res> {
  __$$RevenueImplCopyWithImpl(
    _$RevenueImpl _value,
    $Res Function(_$RevenueImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Revenue
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? campaignId = freezed,
    Object? source = freezed,
    Object? amount = null,
    Object? date = null,
    Object? description = freezed,
  }) {
    return _then(
      _$RevenueImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        farmId: null == farmId
            ? _value.farmId
            : farmId // ignore: cast_nullable_to_non_nullable
                  as String,
        campaignId: freezed == campaignId
            ? _value.campaignId
            : campaignId // ignore: cast_nullable_to_non_nullable
                  as String?,
        source: freezed == source
            ? _value.source
            : source // ignore: cast_nullable_to_non_nullable
                  as String?,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$RevenueImpl implements _Revenue {
  const _$RevenueImpl({
    required this.id,
    @JsonKey(name: 'farm_id') required this.farmId,
    @JsonKey(name: 'campaign_id') this.campaignId,
    this.source,
    required this.amount,
    required this.date,
    this.description,
  });

  factory _$RevenueImpl.fromJson(Map<String, dynamic> json) =>
      _$$RevenueImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'farm_id')
  final String farmId;
  @override
  @JsonKey(name: 'campaign_id')
  final String? campaignId;
  @override
  final String? source;
  @override
  final double amount;
  @override
  final DateTime date;
  @override
  final String? description;

  @override
  String toString() {
    return 'Revenue(id: $id, farmId: $farmId, campaignId: $campaignId, source: $source, amount: $amount, date: $date, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RevenueImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.farmId, farmId) || other.farmId == farmId) &&
            (identical(other.campaignId, campaignId) ||
                other.campaignId == campaignId) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    farmId,
    campaignId,
    source,
    amount,
    date,
    description,
  );

  /// Create a copy of Revenue
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RevenueImplCopyWith<_$RevenueImpl> get copyWith =>
      __$$RevenueImplCopyWithImpl<_$RevenueImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RevenueImplToJson(this);
  }
}

abstract class _Revenue implements Revenue {
  const factory _Revenue({
    required final String id,
    @JsonKey(name: 'farm_id') required final String farmId,
    @JsonKey(name: 'campaign_id') final String? campaignId,
    final String? source,
    required final double amount,
    required final DateTime date,
    final String? description,
  }) = _$RevenueImpl;

  factory _Revenue.fromJson(Map<String, dynamic> json) = _$RevenueImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'farm_id')
  String get farmId;
  @override
  @JsonKey(name: 'campaign_id')
  String? get campaignId;
  @override
  String? get source;
  @override
  double get amount;
  @override
  DateTime get date;
  @override
  String? get description;

  /// Create a copy of Revenue
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RevenueImplCopyWith<_$RevenueImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

FarmSummary _$FarmSummaryFromJson(Map<String, dynamic> json) {
  return _FarmSummary.fromJson(json);
}

/// @nodoc
mixin _$FarmSummary {
  @JsonKey(name: 'farm_id')
  String get farmId => throw _privateConstructorUsedError;
  @JsonKey(name: 'campaign_id')
  String? get campaignId => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_expenses')
  double get totalExpenses => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_revenues')
  double get totalRevenues => throw _privateConstructorUsedError;
  @JsonKey(name: 'gross_result')
  double get grossResult => throw _privateConstructorUsedError;
  @JsonKey(name: 'cultivated_area_ha')
  double? get cultivatedAreaHa => throw _privateConstructorUsedError;
  @JsonKey(name: 'cost_per_ha')
  double? get costPerHa => throw _privateConstructorUsedError;
  @JsonKey(name: 'harvest_kg')
  double get harvestKg => throw _privateConstructorUsedError;
  @JsonKey(name: 'yield_kg_per_ha')
  double? get yieldKgPerHa => throw _privateConstructorUsedError;

  /// Serializes this FarmSummary to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FarmSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FarmSummaryCopyWith<FarmSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FarmSummaryCopyWith<$Res> {
  factory $FarmSummaryCopyWith(
    FarmSummary value,
    $Res Function(FarmSummary) then,
  ) = _$FarmSummaryCopyWithImpl<$Res, FarmSummary>;
  @useResult
  $Res call({
    @JsonKey(name: 'farm_id') String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    @JsonKey(name: 'total_expenses') double totalExpenses,
    @JsonKey(name: 'total_revenues') double totalRevenues,
    @JsonKey(name: 'gross_result') double grossResult,
    @JsonKey(name: 'cultivated_area_ha') double? cultivatedAreaHa,
    @JsonKey(name: 'cost_per_ha') double? costPerHa,
    @JsonKey(name: 'harvest_kg') double harvestKg,
    @JsonKey(name: 'yield_kg_per_ha') double? yieldKgPerHa,
  });
}

/// @nodoc
class _$FarmSummaryCopyWithImpl<$Res, $Val extends FarmSummary>
    implements $FarmSummaryCopyWith<$Res> {
  _$FarmSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FarmSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? farmId = null,
    Object? campaignId = freezed,
    Object? totalExpenses = null,
    Object? totalRevenues = null,
    Object? grossResult = null,
    Object? cultivatedAreaHa = freezed,
    Object? costPerHa = freezed,
    Object? harvestKg = null,
    Object? yieldKgPerHa = freezed,
  }) {
    return _then(
      _value.copyWith(
            farmId: null == farmId
                ? _value.farmId
                : farmId // ignore: cast_nullable_to_non_nullable
                      as String,
            campaignId: freezed == campaignId
                ? _value.campaignId
                : campaignId // ignore: cast_nullable_to_non_nullable
                      as String?,
            totalExpenses: null == totalExpenses
                ? _value.totalExpenses
                : totalExpenses // ignore: cast_nullable_to_non_nullable
                      as double,
            totalRevenues: null == totalRevenues
                ? _value.totalRevenues
                : totalRevenues // ignore: cast_nullable_to_non_nullable
                      as double,
            grossResult: null == grossResult
                ? _value.grossResult
                : grossResult // ignore: cast_nullable_to_non_nullable
                      as double,
            cultivatedAreaHa: freezed == cultivatedAreaHa
                ? _value.cultivatedAreaHa
                : cultivatedAreaHa // ignore: cast_nullable_to_non_nullable
                      as double?,
            costPerHa: freezed == costPerHa
                ? _value.costPerHa
                : costPerHa // ignore: cast_nullable_to_non_nullable
                      as double?,
            harvestKg: null == harvestKg
                ? _value.harvestKg
                : harvestKg // ignore: cast_nullable_to_non_nullable
                      as double,
            yieldKgPerHa: freezed == yieldKgPerHa
                ? _value.yieldKgPerHa
                : yieldKgPerHa // ignore: cast_nullable_to_non_nullable
                      as double?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FarmSummaryImplCopyWith<$Res>
    implements $FarmSummaryCopyWith<$Res> {
  factory _$$FarmSummaryImplCopyWith(
    _$FarmSummaryImpl value,
    $Res Function(_$FarmSummaryImpl) then,
  ) = __$$FarmSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'farm_id') String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    @JsonKey(name: 'total_expenses') double totalExpenses,
    @JsonKey(name: 'total_revenues') double totalRevenues,
    @JsonKey(name: 'gross_result') double grossResult,
    @JsonKey(name: 'cultivated_area_ha') double? cultivatedAreaHa,
    @JsonKey(name: 'cost_per_ha') double? costPerHa,
    @JsonKey(name: 'harvest_kg') double harvestKg,
    @JsonKey(name: 'yield_kg_per_ha') double? yieldKgPerHa,
  });
}

/// @nodoc
class __$$FarmSummaryImplCopyWithImpl<$Res>
    extends _$FarmSummaryCopyWithImpl<$Res, _$FarmSummaryImpl>
    implements _$$FarmSummaryImplCopyWith<$Res> {
  __$$FarmSummaryImplCopyWithImpl(
    _$FarmSummaryImpl _value,
    $Res Function(_$FarmSummaryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FarmSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? farmId = null,
    Object? campaignId = freezed,
    Object? totalExpenses = null,
    Object? totalRevenues = null,
    Object? grossResult = null,
    Object? cultivatedAreaHa = freezed,
    Object? costPerHa = freezed,
    Object? harvestKg = null,
    Object? yieldKgPerHa = freezed,
  }) {
    return _then(
      _$FarmSummaryImpl(
        farmId: null == farmId
            ? _value.farmId
            : farmId // ignore: cast_nullable_to_non_nullable
                  as String,
        campaignId: freezed == campaignId
            ? _value.campaignId
            : campaignId // ignore: cast_nullable_to_non_nullable
                  as String?,
        totalExpenses: null == totalExpenses
            ? _value.totalExpenses
            : totalExpenses // ignore: cast_nullable_to_non_nullable
                  as double,
        totalRevenues: null == totalRevenues
            ? _value.totalRevenues
            : totalRevenues // ignore: cast_nullable_to_non_nullable
                  as double,
        grossResult: null == grossResult
            ? _value.grossResult
            : grossResult // ignore: cast_nullable_to_non_nullable
                  as double,
        cultivatedAreaHa: freezed == cultivatedAreaHa
            ? _value.cultivatedAreaHa
            : cultivatedAreaHa // ignore: cast_nullable_to_non_nullable
                  as double?,
        costPerHa: freezed == costPerHa
            ? _value.costPerHa
            : costPerHa // ignore: cast_nullable_to_non_nullable
                  as double?,
        harvestKg: null == harvestKg
            ? _value.harvestKg
            : harvestKg // ignore: cast_nullable_to_non_nullable
                  as double,
        yieldKgPerHa: freezed == yieldKgPerHa
            ? _value.yieldKgPerHa
            : yieldKgPerHa // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$FarmSummaryImpl implements _FarmSummary {
  const _$FarmSummaryImpl({
    @JsonKey(name: 'farm_id') required this.farmId,
    @JsonKey(name: 'campaign_id') this.campaignId,
    @JsonKey(name: 'total_expenses') required this.totalExpenses,
    @JsonKey(name: 'total_revenues') required this.totalRevenues,
    @JsonKey(name: 'gross_result') required this.grossResult,
    @JsonKey(name: 'cultivated_area_ha') this.cultivatedAreaHa,
    @JsonKey(name: 'cost_per_ha') this.costPerHa,
    @JsonKey(name: 'harvest_kg') required this.harvestKg,
    @JsonKey(name: 'yield_kg_per_ha') this.yieldKgPerHa,
  });

  factory _$FarmSummaryImpl.fromJson(Map<String, dynamic> json) =>
      _$$FarmSummaryImplFromJson(json);

  @override
  @JsonKey(name: 'farm_id')
  final String farmId;
  @override
  @JsonKey(name: 'campaign_id')
  final String? campaignId;
  @override
  @JsonKey(name: 'total_expenses')
  final double totalExpenses;
  @override
  @JsonKey(name: 'total_revenues')
  final double totalRevenues;
  @override
  @JsonKey(name: 'gross_result')
  final double grossResult;
  @override
  @JsonKey(name: 'cultivated_area_ha')
  final double? cultivatedAreaHa;
  @override
  @JsonKey(name: 'cost_per_ha')
  final double? costPerHa;
  @override
  @JsonKey(name: 'harvest_kg')
  final double harvestKg;
  @override
  @JsonKey(name: 'yield_kg_per_ha')
  final double? yieldKgPerHa;

  @override
  String toString() {
    return 'FarmSummary(farmId: $farmId, campaignId: $campaignId, totalExpenses: $totalExpenses, totalRevenues: $totalRevenues, grossResult: $grossResult, cultivatedAreaHa: $cultivatedAreaHa, costPerHa: $costPerHa, harvestKg: $harvestKg, yieldKgPerHa: $yieldKgPerHa)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FarmSummaryImpl &&
            (identical(other.farmId, farmId) || other.farmId == farmId) &&
            (identical(other.campaignId, campaignId) ||
                other.campaignId == campaignId) &&
            (identical(other.totalExpenses, totalExpenses) ||
                other.totalExpenses == totalExpenses) &&
            (identical(other.totalRevenues, totalRevenues) ||
                other.totalRevenues == totalRevenues) &&
            (identical(other.grossResult, grossResult) ||
                other.grossResult == grossResult) &&
            (identical(other.cultivatedAreaHa, cultivatedAreaHa) ||
                other.cultivatedAreaHa == cultivatedAreaHa) &&
            (identical(other.costPerHa, costPerHa) ||
                other.costPerHa == costPerHa) &&
            (identical(other.harvestKg, harvestKg) ||
                other.harvestKg == harvestKg) &&
            (identical(other.yieldKgPerHa, yieldKgPerHa) ||
                other.yieldKgPerHa == yieldKgPerHa));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    farmId,
    campaignId,
    totalExpenses,
    totalRevenues,
    grossResult,
    cultivatedAreaHa,
    costPerHa,
    harvestKg,
    yieldKgPerHa,
  );

  /// Create a copy of FarmSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FarmSummaryImplCopyWith<_$FarmSummaryImpl> get copyWith =>
      __$$FarmSummaryImplCopyWithImpl<_$FarmSummaryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FarmSummaryImplToJson(this);
  }
}

abstract class _FarmSummary implements FarmSummary {
  const factory _FarmSummary({
    @JsonKey(name: 'farm_id') required final String farmId,
    @JsonKey(name: 'campaign_id') final String? campaignId,
    @JsonKey(name: 'total_expenses') required final double totalExpenses,
    @JsonKey(name: 'total_revenues') required final double totalRevenues,
    @JsonKey(name: 'gross_result') required final double grossResult,
    @JsonKey(name: 'cultivated_area_ha') final double? cultivatedAreaHa,
    @JsonKey(name: 'cost_per_ha') final double? costPerHa,
    @JsonKey(name: 'harvest_kg') required final double harvestKg,
    @JsonKey(name: 'yield_kg_per_ha') final double? yieldKgPerHa,
  }) = _$FarmSummaryImpl;

  factory _FarmSummary.fromJson(Map<String, dynamic> json) =
      _$FarmSummaryImpl.fromJson;

  @override
  @JsonKey(name: 'farm_id')
  String get farmId;
  @override
  @JsonKey(name: 'campaign_id')
  String? get campaignId;
  @override
  @JsonKey(name: 'total_expenses')
  double get totalExpenses;
  @override
  @JsonKey(name: 'total_revenues')
  double get totalRevenues;
  @override
  @JsonKey(name: 'gross_result')
  double get grossResult;
  @override
  @JsonKey(name: 'cultivated_area_ha')
  double? get cultivatedAreaHa;
  @override
  @JsonKey(name: 'cost_per_ha')
  double? get costPerHa;
  @override
  @JsonKey(name: 'harvest_kg')
  double get harvestKg;
  @override
  @JsonKey(name: 'yield_kg_per_ha')
  double? get yieldKgPerHa;

  /// Create a copy of FarmSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FarmSummaryImplCopyWith<_$FarmSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PlantingDetail _$PlantingDetailFromJson(Map<String, dynamic> json) {
  return _PlantingDetail.fromJson(json);
}

/// @nodoc
mixin _$PlantingDetail {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'campaign_id')
  String get campaignId => throw _privateConstructorUsedError;
  @JsonKey(name: 'parcel_id')
  String? get parcelId => throw _privateConstructorUsedError;
  @JsonKey(name: 'crop_name')
  String get cropName => throw _privateConstructorUsedError;
  String? get variety => throw _privateConstructorUsedError;
  @JsonKey(name: 'area_ha')
  double? get areaHa => throw _privateConstructorUsedError;
  @JsonKey(name: 'sowing_date')
  DateTime? get sowingDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'expected_harvest_date')
  DateTime? get expectedHarvestDate => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  List<Activity> get activities => throw _privateConstructorUsedError;
  List<Harvest> get harvests => throw _privateConstructorUsedError;

  /// Serializes this PlantingDetail to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PlantingDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PlantingDetailCopyWith<PlantingDetail> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlantingDetailCopyWith<$Res> {
  factory $PlantingDetailCopyWith(
    PlantingDetail value,
    $Res Function(PlantingDetail) then,
  ) = _$PlantingDetailCopyWithImpl<$Res, PlantingDetail>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'campaign_id') String campaignId,
    @JsonKey(name: 'parcel_id') String? parcelId,
    @JsonKey(name: 'crop_name') String cropName,
    String? variety,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'sowing_date') DateTime? sowingDate,
    @JsonKey(name: 'expected_harvest_date') DateTime? expectedHarvestDate,
    String status,
    String? notes,
    List<Activity> activities,
    List<Harvest> harvests,
  });
}

/// @nodoc
class _$PlantingDetailCopyWithImpl<$Res, $Val extends PlantingDetail>
    implements $PlantingDetailCopyWith<$Res> {
  _$PlantingDetailCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PlantingDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? campaignId = null,
    Object? parcelId = freezed,
    Object? cropName = null,
    Object? variety = freezed,
    Object? areaHa = freezed,
    Object? sowingDate = freezed,
    Object? expectedHarvestDate = freezed,
    Object? status = null,
    Object? notes = freezed,
    Object? activities = null,
    Object? harvests = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            campaignId: null == campaignId
                ? _value.campaignId
                : campaignId // ignore: cast_nullable_to_non_nullable
                      as String,
            parcelId: freezed == parcelId
                ? _value.parcelId
                : parcelId // ignore: cast_nullable_to_non_nullable
                      as String?,
            cropName: null == cropName
                ? _value.cropName
                : cropName // ignore: cast_nullable_to_non_nullable
                      as String,
            variety: freezed == variety
                ? _value.variety
                : variety // ignore: cast_nullable_to_non_nullable
                      as String?,
            areaHa: freezed == areaHa
                ? _value.areaHa
                : areaHa // ignore: cast_nullable_to_non_nullable
                      as double?,
            sowingDate: freezed == sowingDate
                ? _value.sowingDate
                : sowingDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            expectedHarvestDate: freezed == expectedHarvestDate
                ? _value.expectedHarvestDate
                : expectedHarvestDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            activities: null == activities
                ? _value.activities
                : activities // ignore: cast_nullable_to_non_nullable
                      as List<Activity>,
            harvests: null == harvests
                ? _value.harvests
                : harvests // ignore: cast_nullable_to_non_nullable
                      as List<Harvest>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PlantingDetailImplCopyWith<$Res>
    implements $PlantingDetailCopyWith<$Res> {
  factory _$$PlantingDetailImplCopyWith(
    _$PlantingDetailImpl value,
    $Res Function(_$PlantingDetailImpl) then,
  ) = __$$PlantingDetailImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'campaign_id') String campaignId,
    @JsonKey(name: 'parcel_id') String? parcelId,
    @JsonKey(name: 'crop_name') String cropName,
    String? variety,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'sowing_date') DateTime? sowingDate,
    @JsonKey(name: 'expected_harvest_date') DateTime? expectedHarvestDate,
    String status,
    String? notes,
    List<Activity> activities,
    List<Harvest> harvests,
  });
}

/// @nodoc
class __$$PlantingDetailImplCopyWithImpl<$Res>
    extends _$PlantingDetailCopyWithImpl<$Res, _$PlantingDetailImpl>
    implements _$$PlantingDetailImplCopyWith<$Res> {
  __$$PlantingDetailImplCopyWithImpl(
    _$PlantingDetailImpl _value,
    $Res Function(_$PlantingDetailImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PlantingDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? campaignId = null,
    Object? parcelId = freezed,
    Object? cropName = null,
    Object? variety = freezed,
    Object? areaHa = freezed,
    Object? sowingDate = freezed,
    Object? expectedHarvestDate = freezed,
    Object? status = null,
    Object? notes = freezed,
    Object? activities = null,
    Object? harvests = null,
  }) {
    return _then(
      _$PlantingDetailImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        campaignId: null == campaignId
            ? _value.campaignId
            : campaignId // ignore: cast_nullable_to_non_nullable
                  as String,
        parcelId: freezed == parcelId
            ? _value.parcelId
            : parcelId // ignore: cast_nullable_to_non_nullable
                  as String?,
        cropName: null == cropName
            ? _value.cropName
            : cropName // ignore: cast_nullable_to_non_nullable
                  as String,
        variety: freezed == variety
            ? _value.variety
            : variety // ignore: cast_nullable_to_non_nullable
                  as String?,
        areaHa: freezed == areaHa
            ? _value.areaHa
            : areaHa // ignore: cast_nullable_to_non_nullable
                  as double?,
        sowingDate: freezed == sowingDate
            ? _value.sowingDate
            : sowingDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        expectedHarvestDate: freezed == expectedHarvestDate
            ? _value.expectedHarvestDate
            : expectedHarvestDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        activities: null == activities
            ? _value._activities
            : activities // ignore: cast_nullable_to_non_nullable
                  as List<Activity>,
        harvests: null == harvests
            ? _value._harvests
            : harvests // ignore: cast_nullable_to_non_nullable
                  as List<Harvest>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PlantingDetailImpl implements _PlantingDetail {
  const _$PlantingDetailImpl({
    required this.id,
    @JsonKey(name: 'campaign_id') required this.campaignId,
    @JsonKey(name: 'parcel_id') this.parcelId,
    @JsonKey(name: 'crop_name') required this.cropName,
    this.variety,
    @JsonKey(name: 'area_ha') this.areaHa,
    @JsonKey(name: 'sowing_date') this.sowingDate,
    @JsonKey(name: 'expected_harvest_date') this.expectedHarvestDate,
    required this.status,
    this.notes,
    final List<Activity> activities = const [],
    final List<Harvest> harvests = const [],
  }) : _activities = activities,
       _harvests = harvests;

  factory _$PlantingDetailImpl.fromJson(Map<String, dynamic> json) =>
      _$$PlantingDetailImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'campaign_id')
  final String campaignId;
  @override
  @JsonKey(name: 'parcel_id')
  final String? parcelId;
  @override
  @JsonKey(name: 'crop_name')
  final String cropName;
  @override
  final String? variety;
  @override
  @JsonKey(name: 'area_ha')
  final double? areaHa;
  @override
  @JsonKey(name: 'sowing_date')
  final DateTime? sowingDate;
  @override
  @JsonKey(name: 'expected_harvest_date')
  final DateTime? expectedHarvestDate;
  @override
  final String status;
  @override
  final String? notes;
  final List<Activity> _activities;
  @override
  @JsonKey()
  List<Activity> get activities {
    if (_activities is EqualUnmodifiableListView) return _activities;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_activities);
  }

  final List<Harvest> _harvests;
  @override
  @JsonKey()
  List<Harvest> get harvests {
    if (_harvests is EqualUnmodifiableListView) return _harvests;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_harvests);
  }

  @override
  String toString() {
    return 'PlantingDetail(id: $id, campaignId: $campaignId, parcelId: $parcelId, cropName: $cropName, variety: $variety, areaHa: $areaHa, sowingDate: $sowingDate, expectedHarvestDate: $expectedHarvestDate, status: $status, notes: $notes, activities: $activities, harvests: $harvests)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlantingDetailImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.campaignId, campaignId) ||
                other.campaignId == campaignId) &&
            (identical(other.parcelId, parcelId) ||
                other.parcelId == parcelId) &&
            (identical(other.cropName, cropName) ||
                other.cropName == cropName) &&
            (identical(other.variety, variety) || other.variety == variety) &&
            (identical(other.areaHa, areaHa) || other.areaHa == areaHa) &&
            (identical(other.sowingDate, sowingDate) ||
                other.sowingDate == sowingDate) &&
            (identical(other.expectedHarvestDate, expectedHarvestDate) ||
                other.expectedHarvestDate == expectedHarvestDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            const DeepCollectionEquality().equals(
              other._activities,
              _activities,
            ) &&
            const DeepCollectionEquality().equals(other._harvests, _harvests));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    campaignId,
    parcelId,
    cropName,
    variety,
    areaHa,
    sowingDate,
    expectedHarvestDate,
    status,
    notes,
    const DeepCollectionEquality().hash(_activities),
    const DeepCollectionEquality().hash(_harvests),
  );

  /// Create a copy of PlantingDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlantingDetailImplCopyWith<_$PlantingDetailImpl> get copyWith =>
      __$$PlantingDetailImplCopyWithImpl<_$PlantingDetailImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PlantingDetailImplToJson(this);
  }
}

abstract class _PlantingDetail implements PlantingDetail {
  const factory _PlantingDetail({
    required final String id,
    @JsonKey(name: 'campaign_id') required final String campaignId,
    @JsonKey(name: 'parcel_id') final String? parcelId,
    @JsonKey(name: 'crop_name') required final String cropName,
    final String? variety,
    @JsonKey(name: 'area_ha') final double? areaHa,
    @JsonKey(name: 'sowing_date') final DateTime? sowingDate,
    @JsonKey(name: 'expected_harvest_date') final DateTime? expectedHarvestDate,
    required final String status,
    final String? notes,
    final List<Activity> activities,
    final List<Harvest> harvests,
  }) = _$PlantingDetailImpl;

  factory _PlantingDetail.fromJson(Map<String, dynamic> json) =
      _$PlantingDetailImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'campaign_id')
  String get campaignId;
  @override
  @JsonKey(name: 'parcel_id')
  String? get parcelId;
  @override
  @JsonKey(name: 'crop_name')
  String get cropName;
  @override
  String? get variety;
  @override
  @JsonKey(name: 'area_ha')
  double? get areaHa;
  @override
  @JsonKey(name: 'sowing_date')
  DateTime? get sowingDate;
  @override
  @JsonKey(name: 'expected_harvest_date')
  DateTime? get expectedHarvestDate;
  @override
  String get status;
  @override
  String? get notes;
  @override
  List<Activity> get activities;
  @override
  List<Harvest> get harvests;

  /// Create a copy of PlantingDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlantingDetailImplCopyWith<_$PlantingDetailImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CampaignDetail _$CampaignDetailFromJson(Map<String, dynamic> json) {
  return _CampaignDetail.fromJson(json);
}

/// @nodoc
mixin _$CampaignDetail {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'farm_id')
  String get farmId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get season => throw _privateConstructorUsedError;
  @JsonKey(name: 'start_date')
  DateTime? get startDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'end_date')
  DateTime? get endDate => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  List<PlantingDetail> get plantings => throw _privateConstructorUsedError;

  /// Serializes this CampaignDetail to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CampaignDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CampaignDetailCopyWith<CampaignDetail> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CampaignDetailCopyWith<$Res> {
  factory $CampaignDetailCopyWith(
    CampaignDetail value,
    $Res Function(CampaignDetail) then,
  ) = _$CampaignDetailCopyWithImpl<$Res, CampaignDetail>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    String name,
    String? season,
    @JsonKey(name: 'start_date') DateTime? startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    String status,
    String? notes,
    List<PlantingDetail> plantings,
  });
}

/// @nodoc
class _$CampaignDetailCopyWithImpl<$Res, $Val extends CampaignDetail>
    implements $CampaignDetailCopyWith<$Res> {
  _$CampaignDetailCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CampaignDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? name = null,
    Object? season = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? status = null,
    Object? notes = freezed,
    Object? plantings = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            farmId: null == farmId
                ? _value.farmId
                : farmId // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            season: freezed == season
                ? _value.season
                : season // ignore: cast_nullable_to_non_nullable
                      as String?,
            startDate: freezed == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            endDate: freezed == endDate
                ? _value.endDate
                : endDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            plantings: null == plantings
                ? _value.plantings
                : plantings // ignore: cast_nullable_to_non_nullable
                      as List<PlantingDetail>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CampaignDetailImplCopyWith<$Res>
    implements $CampaignDetailCopyWith<$Res> {
  factory _$$CampaignDetailImplCopyWith(
    _$CampaignDetailImpl value,
    $Res Function(_$CampaignDetailImpl) then,
  ) = __$$CampaignDetailImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'farm_id') String farmId,
    String name,
    String? season,
    @JsonKey(name: 'start_date') DateTime? startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    String status,
    String? notes,
    List<PlantingDetail> plantings,
  });
}

/// @nodoc
class __$$CampaignDetailImplCopyWithImpl<$Res>
    extends _$CampaignDetailCopyWithImpl<$Res, _$CampaignDetailImpl>
    implements _$$CampaignDetailImplCopyWith<$Res> {
  __$$CampaignDetailImplCopyWithImpl(
    _$CampaignDetailImpl _value,
    $Res Function(_$CampaignDetailImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CampaignDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? farmId = null,
    Object? name = null,
    Object? season = freezed,
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? status = null,
    Object? notes = freezed,
    Object? plantings = null,
  }) {
    return _then(
      _$CampaignDetailImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        farmId: null == farmId
            ? _value.farmId
            : farmId // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        season: freezed == season
            ? _value.season
            : season // ignore: cast_nullable_to_non_nullable
                  as String?,
        startDate: freezed == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        endDate: freezed == endDate
            ? _value.endDate
            : endDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        plantings: null == plantings
            ? _value._plantings
            : plantings // ignore: cast_nullable_to_non_nullable
                  as List<PlantingDetail>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CampaignDetailImpl implements _CampaignDetail {
  const _$CampaignDetailImpl({
    required this.id,
    @JsonKey(name: 'farm_id') required this.farmId,
    required this.name,
    this.season,
    @JsonKey(name: 'start_date') this.startDate,
    @JsonKey(name: 'end_date') this.endDate,
    required this.status,
    this.notes,
    final List<PlantingDetail> plantings = const [],
  }) : _plantings = plantings;

  factory _$CampaignDetailImpl.fromJson(Map<String, dynamic> json) =>
      _$$CampaignDetailImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'farm_id')
  final String farmId;
  @override
  final String name;
  @override
  final String? season;
  @override
  @JsonKey(name: 'start_date')
  final DateTime? startDate;
  @override
  @JsonKey(name: 'end_date')
  final DateTime? endDate;
  @override
  final String status;
  @override
  final String? notes;
  final List<PlantingDetail> _plantings;
  @override
  @JsonKey()
  List<PlantingDetail> get plantings {
    if (_plantings is EqualUnmodifiableListView) return _plantings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_plantings);
  }

  @override
  String toString() {
    return 'CampaignDetail(id: $id, farmId: $farmId, name: $name, season: $season, startDate: $startDate, endDate: $endDate, status: $status, notes: $notes, plantings: $plantings)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CampaignDetailImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.farmId, farmId) || other.farmId == farmId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.season, season) || other.season == season) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            const DeepCollectionEquality().equals(
              other._plantings,
              _plantings,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    farmId,
    name,
    season,
    startDate,
    endDate,
    status,
    notes,
    const DeepCollectionEquality().hash(_plantings),
  );

  /// Create a copy of CampaignDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CampaignDetailImplCopyWith<_$CampaignDetailImpl> get copyWith =>
      __$$CampaignDetailImplCopyWithImpl<_$CampaignDetailImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$CampaignDetailImplToJson(this);
  }
}

abstract class _CampaignDetail implements CampaignDetail {
  const factory _CampaignDetail({
    required final String id,
    @JsonKey(name: 'farm_id') required final String farmId,
    required final String name,
    final String? season,
    @JsonKey(name: 'start_date') final DateTime? startDate,
    @JsonKey(name: 'end_date') final DateTime? endDate,
    required final String status,
    final String? notes,
    final List<PlantingDetail> plantings,
  }) = _$CampaignDetailImpl;

  factory _CampaignDetail.fromJson(Map<String, dynamic> json) =
      _$CampaignDetailImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'farm_id')
  String get farmId;
  @override
  String get name;
  @override
  String? get season;
  @override
  @JsonKey(name: 'start_date')
  DateTime? get startDate;
  @override
  @JsonKey(name: 'end_date')
  DateTime? get endDate;
  @override
  String get status;
  @override
  String? get notes;
  @override
  List<PlantingDetail> get plantings;

  /// Create a copy of CampaignDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CampaignDetailImplCopyWith<_$CampaignDetailImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

FarmDetail _$FarmDetailFromJson(Map<String, dynamic> json) {
  return _FarmDetail.fromJson(json);
}

/// @nodoc
mixin _$FarmDetail {
  Farm get farm => throw _privateConstructorUsedError;
  FarmSummary get summary => throw _privateConstructorUsedError;
  List<Parcel> get parcels => throw _privateConstructorUsedError;
  List<CampaignDetail> get campaigns => throw _privateConstructorUsedError;
  List<Expense> get expenses => throw _privateConstructorUsedError;
  List<Revenue> get revenues => throw _privateConstructorUsedError;

  /// Serializes this FarmDetail to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FarmDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FarmDetailCopyWith<FarmDetail> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FarmDetailCopyWith<$Res> {
  factory $FarmDetailCopyWith(
    FarmDetail value,
    $Res Function(FarmDetail) then,
  ) = _$FarmDetailCopyWithImpl<$Res, FarmDetail>;
  @useResult
  $Res call({
    Farm farm,
    FarmSummary summary,
    List<Parcel> parcels,
    List<CampaignDetail> campaigns,
    List<Expense> expenses,
    List<Revenue> revenues,
  });

  $FarmCopyWith<$Res> get farm;
  $FarmSummaryCopyWith<$Res> get summary;
}

/// @nodoc
class _$FarmDetailCopyWithImpl<$Res, $Val extends FarmDetail>
    implements $FarmDetailCopyWith<$Res> {
  _$FarmDetailCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FarmDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? farm = null,
    Object? summary = null,
    Object? parcels = null,
    Object? campaigns = null,
    Object? expenses = null,
    Object? revenues = null,
  }) {
    return _then(
      _value.copyWith(
            farm: null == farm
                ? _value.farm
                : farm // ignore: cast_nullable_to_non_nullable
                      as Farm,
            summary: null == summary
                ? _value.summary
                : summary // ignore: cast_nullable_to_non_nullable
                      as FarmSummary,
            parcels: null == parcels
                ? _value.parcels
                : parcels // ignore: cast_nullable_to_non_nullable
                      as List<Parcel>,
            campaigns: null == campaigns
                ? _value.campaigns
                : campaigns // ignore: cast_nullable_to_non_nullable
                      as List<CampaignDetail>,
            expenses: null == expenses
                ? _value.expenses
                : expenses // ignore: cast_nullable_to_non_nullable
                      as List<Expense>,
            revenues: null == revenues
                ? _value.revenues
                : revenues // ignore: cast_nullable_to_non_nullable
                      as List<Revenue>,
          )
          as $Val,
    );
  }

  /// Create a copy of FarmDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FarmCopyWith<$Res> get farm {
    return $FarmCopyWith<$Res>(_value.farm, (value) {
      return _then(_value.copyWith(farm: value) as $Val);
    });
  }

  /// Create a copy of FarmDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FarmSummaryCopyWith<$Res> get summary {
    return $FarmSummaryCopyWith<$Res>(_value.summary, (value) {
      return _then(_value.copyWith(summary: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$FarmDetailImplCopyWith<$Res>
    implements $FarmDetailCopyWith<$Res> {
  factory _$$FarmDetailImplCopyWith(
    _$FarmDetailImpl value,
    $Res Function(_$FarmDetailImpl) then,
  ) = __$$FarmDetailImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    Farm farm,
    FarmSummary summary,
    List<Parcel> parcels,
    List<CampaignDetail> campaigns,
    List<Expense> expenses,
    List<Revenue> revenues,
  });

  @override
  $FarmCopyWith<$Res> get farm;
  @override
  $FarmSummaryCopyWith<$Res> get summary;
}

/// @nodoc
class __$$FarmDetailImplCopyWithImpl<$Res>
    extends _$FarmDetailCopyWithImpl<$Res, _$FarmDetailImpl>
    implements _$$FarmDetailImplCopyWith<$Res> {
  __$$FarmDetailImplCopyWithImpl(
    _$FarmDetailImpl _value,
    $Res Function(_$FarmDetailImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FarmDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? farm = null,
    Object? summary = null,
    Object? parcels = null,
    Object? campaigns = null,
    Object? expenses = null,
    Object? revenues = null,
  }) {
    return _then(
      _$FarmDetailImpl(
        farm: null == farm
            ? _value.farm
            : farm // ignore: cast_nullable_to_non_nullable
                  as Farm,
        summary: null == summary
            ? _value.summary
            : summary // ignore: cast_nullable_to_non_nullable
                  as FarmSummary,
        parcels: null == parcels
            ? _value._parcels
            : parcels // ignore: cast_nullable_to_non_nullable
                  as List<Parcel>,
        campaigns: null == campaigns
            ? _value._campaigns
            : campaigns // ignore: cast_nullable_to_non_nullable
                  as List<CampaignDetail>,
        expenses: null == expenses
            ? _value._expenses
            : expenses // ignore: cast_nullable_to_non_nullable
                  as List<Expense>,
        revenues: null == revenues
            ? _value._revenues
            : revenues // ignore: cast_nullable_to_non_nullable
                  as List<Revenue>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$FarmDetailImpl implements _FarmDetail {
  const _$FarmDetailImpl({
    required this.farm,
    required this.summary,
    final List<Parcel> parcels = const [],
    final List<CampaignDetail> campaigns = const [],
    final List<Expense> expenses = const [],
    final List<Revenue> revenues = const [],
  }) : _parcels = parcels,
       _campaigns = campaigns,
       _expenses = expenses,
       _revenues = revenues;

  factory _$FarmDetailImpl.fromJson(Map<String, dynamic> json) =>
      _$$FarmDetailImplFromJson(json);

  @override
  final Farm farm;
  @override
  final FarmSummary summary;
  final List<Parcel> _parcels;
  @override
  @JsonKey()
  List<Parcel> get parcels {
    if (_parcels is EqualUnmodifiableListView) return _parcels;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_parcels);
  }

  final List<CampaignDetail> _campaigns;
  @override
  @JsonKey()
  List<CampaignDetail> get campaigns {
    if (_campaigns is EqualUnmodifiableListView) return _campaigns;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_campaigns);
  }

  final List<Expense> _expenses;
  @override
  @JsonKey()
  List<Expense> get expenses {
    if (_expenses is EqualUnmodifiableListView) return _expenses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_expenses);
  }

  final List<Revenue> _revenues;
  @override
  @JsonKey()
  List<Revenue> get revenues {
    if (_revenues is EqualUnmodifiableListView) return _revenues;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_revenues);
  }

  @override
  String toString() {
    return 'FarmDetail(farm: $farm, summary: $summary, parcels: $parcels, campaigns: $campaigns, expenses: $expenses, revenues: $revenues)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FarmDetailImpl &&
            (identical(other.farm, farm) || other.farm == farm) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other._parcels, _parcels) &&
            const DeepCollectionEquality().equals(
              other._campaigns,
              _campaigns,
            ) &&
            const DeepCollectionEquality().equals(other._expenses, _expenses) &&
            const DeepCollectionEquality().equals(other._revenues, _revenues));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    farm,
    summary,
    const DeepCollectionEquality().hash(_parcels),
    const DeepCollectionEquality().hash(_campaigns),
    const DeepCollectionEquality().hash(_expenses),
    const DeepCollectionEquality().hash(_revenues),
  );

  /// Create a copy of FarmDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FarmDetailImplCopyWith<_$FarmDetailImpl> get copyWith =>
      __$$FarmDetailImplCopyWithImpl<_$FarmDetailImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FarmDetailImplToJson(this);
  }
}

abstract class _FarmDetail implements FarmDetail {
  const factory _FarmDetail({
    required final Farm farm,
    required final FarmSummary summary,
    final List<Parcel> parcels,
    final List<CampaignDetail> campaigns,
    final List<Expense> expenses,
    final List<Revenue> revenues,
  }) = _$FarmDetailImpl;

  factory _FarmDetail.fromJson(Map<String, dynamic> json) =
      _$FarmDetailImpl.fromJson;

  @override
  Farm get farm;
  @override
  FarmSummary get summary;
  @override
  List<Parcel> get parcels;
  @override
  List<CampaignDetail> get campaigns;
  @override
  List<Expense> get expenses;
  @override
  List<Revenue> get revenues;

  /// Create a copy of FarmDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FarmDetailImplCopyWith<_$FarmDetailImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

AgricultureOverview _$AgricultureOverviewFromJson(Map<String, dynamic> json) {
  return _AgricultureOverview.fromJson(json);
}

/// @nodoc
mixin _$AgricultureOverview {
  int get farms => throw _privateConstructorUsedError;
  @JsonKey(name: 'active_campaigns')
  int get activeCampaigns => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_expenses')
  double get totalExpenses => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_revenues')
  double get totalRevenues => throw _privateConstructorUsedError;
  @JsonKey(name: 'gross_result')
  double get grossResult => throw _privateConstructorUsedError;

  /// Serializes this AgricultureOverview to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AgricultureOverview
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AgricultureOverviewCopyWith<AgricultureOverview> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AgricultureOverviewCopyWith<$Res> {
  factory $AgricultureOverviewCopyWith(
    AgricultureOverview value,
    $Res Function(AgricultureOverview) then,
  ) = _$AgricultureOverviewCopyWithImpl<$Res, AgricultureOverview>;
  @useResult
  $Res call({
    int farms,
    @JsonKey(name: 'active_campaigns') int activeCampaigns,
    @JsonKey(name: 'total_expenses') double totalExpenses,
    @JsonKey(name: 'total_revenues') double totalRevenues,
    @JsonKey(name: 'gross_result') double grossResult,
  });
}

/// @nodoc
class _$AgricultureOverviewCopyWithImpl<$Res, $Val extends AgricultureOverview>
    implements $AgricultureOverviewCopyWith<$Res> {
  _$AgricultureOverviewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AgricultureOverview
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? farms = null,
    Object? activeCampaigns = null,
    Object? totalExpenses = null,
    Object? totalRevenues = null,
    Object? grossResult = null,
  }) {
    return _then(
      _value.copyWith(
            farms: null == farms
                ? _value.farms
                : farms // ignore: cast_nullable_to_non_nullable
                      as int,
            activeCampaigns: null == activeCampaigns
                ? _value.activeCampaigns
                : activeCampaigns // ignore: cast_nullable_to_non_nullable
                      as int,
            totalExpenses: null == totalExpenses
                ? _value.totalExpenses
                : totalExpenses // ignore: cast_nullable_to_non_nullable
                      as double,
            totalRevenues: null == totalRevenues
                ? _value.totalRevenues
                : totalRevenues // ignore: cast_nullable_to_non_nullable
                      as double,
            grossResult: null == grossResult
                ? _value.grossResult
                : grossResult // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AgricultureOverviewImplCopyWith<$Res>
    implements $AgricultureOverviewCopyWith<$Res> {
  factory _$$AgricultureOverviewImplCopyWith(
    _$AgricultureOverviewImpl value,
    $Res Function(_$AgricultureOverviewImpl) then,
  ) = __$$AgricultureOverviewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int farms,
    @JsonKey(name: 'active_campaigns') int activeCampaigns,
    @JsonKey(name: 'total_expenses') double totalExpenses,
    @JsonKey(name: 'total_revenues') double totalRevenues,
    @JsonKey(name: 'gross_result') double grossResult,
  });
}

/// @nodoc
class __$$AgricultureOverviewImplCopyWithImpl<$Res>
    extends _$AgricultureOverviewCopyWithImpl<$Res, _$AgricultureOverviewImpl>
    implements _$$AgricultureOverviewImplCopyWith<$Res> {
  __$$AgricultureOverviewImplCopyWithImpl(
    _$AgricultureOverviewImpl _value,
    $Res Function(_$AgricultureOverviewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AgricultureOverview
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? farms = null,
    Object? activeCampaigns = null,
    Object? totalExpenses = null,
    Object? totalRevenues = null,
    Object? grossResult = null,
  }) {
    return _then(
      _$AgricultureOverviewImpl(
        farms: null == farms
            ? _value.farms
            : farms // ignore: cast_nullable_to_non_nullable
                  as int,
        activeCampaigns: null == activeCampaigns
            ? _value.activeCampaigns
            : activeCampaigns // ignore: cast_nullable_to_non_nullable
                  as int,
        totalExpenses: null == totalExpenses
            ? _value.totalExpenses
            : totalExpenses // ignore: cast_nullable_to_non_nullable
                  as double,
        totalRevenues: null == totalRevenues
            ? _value.totalRevenues
            : totalRevenues // ignore: cast_nullable_to_non_nullable
                  as double,
        grossResult: null == grossResult
            ? _value.grossResult
            : grossResult // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AgricultureOverviewImpl implements _AgricultureOverview {
  const _$AgricultureOverviewImpl({
    required this.farms,
    @JsonKey(name: 'active_campaigns') required this.activeCampaigns,
    @JsonKey(name: 'total_expenses') required this.totalExpenses,
    @JsonKey(name: 'total_revenues') required this.totalRevenues,
    @JsonKey(name: 'gross_result') required this.grossResult,
  });

  factory _$AgricultureOverviewImpl.fromJson(Map<String, dynamic> json) =>
      _$$AgricultureOverviewImplFromJson(json);

  @override
  final int farms;
  @override
  @JsonKey(name: 'active_campaigns')
  final int activeCampaigns;
  @override
  @JsonKey(name: 'total_expenses')
  final double totalExpenses;
  @override
  @JsonKey(name: 'total_revenues')
  final double totalRevenues;
  @override
  @JsonKey(name: 'gross_result')
  final double grossResult;

  @override
  String toString() {
    return 'AgricultureOverview(farms: $farms, activeCampaigns: $activeCampaigns, totalExpenses: $totalExpenses, totalRevenues: $totalRevenues, grossResult: $grossResult)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AgricultureOverviewImpl &&
            (identical(other.farms, farms) || other.farms == farms) &&
            (identical(other.activeCampaigns, activeCampaigns) ||
                other.activeCampaigns == activeCampaigns) &&
            (identical(other.totalExpenses, totalExpenses) ||
                other.totalExpenses == totalExpenses) &&
            (identical(other.totalRevenues, totalRevenues) ||
                other.totalRevenues == totalRevenues) &&
            (identical(other.grossResult, grossResult) ||
                other.grossResult == grossResult));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    farms,
    activeCampaigns,
    totalExpenses,
    totalRevenues,
    grossResult,
  );

  /// Create a copy of AgricultureOverview
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AgricultureOverviewImplCopyWith<_$AgricultureOverviewImpl> get copyWith =>
      __$$AgricultureOverviewImplCopyWithImpl<_$AgricultureOverviewImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$AgricultureOverviewImplToJson(this);
  }
}

abstract class _AgricultureOverview implements AgricultureOverview {
  const factory _AgricultureOverview({
    required final int farms,
    @JsonKey(name: 'active_campaigns') required final int activeCampaigns,
    @JsonKey(name: 'total_expenses') required final double totalExpenses,
    @JsonKey(name: 'total_revenues') required final double totalRevenues,
    @JsonKey(name: 'gross_result') required final double grossResult,
  }) = _$AgricultureOverviewImpl;

  factory _AgricultureOverview.fromJson(Map<String, dynamic> json) =
      _$AgricultureOverviewImpl.fromJson;

  @override
  int get farms;
  @override
  @JsonKey(name: 'active_campaigns')
  int get activeCampaigns;
  @override
  @JsonKey(name: 'total_expenses')
  double get totalExpenses;
  @override
  @JsonKey(name: 'total_revenues')
  double get totalRevenues;
  @override
  @JsonKey(name: 'gross_result')
  double get grossResult;

  /// Create a copy of AgricultureOverview
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AgricultureOverviewImplCopyWith<_$AgricultureOverviewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

IrrigationEstimate _$IrrigationEstimateFromJson(Map<String, dynamic> json) {
  return _IrrigationEstimate.fromJson(json);
}

/// @nodoc
mixin _$IrrigationEstimate {
  @JsonKey(name: 'etc_mm_per_day')
  double get etcMmPerDay => throw _privateConstructorUsedError;
  @JsonKey(name: 'net_need_mm')
  double get netNeedMm => throw _privateConstructorUsedError;
  @JsonKey(name: 'gross_need_mm')
  double? get grossNeedMm => throw _privateConstructorUsedError;
  @JsonKey(name: 'volume_m3')
  double? get volumeM3 => throw _privateConstructorUsedError;
  @JsonKey(name: 'area_ha')
  double? get areaHa => throw _privateConstructorUsedError;
  @JsonKey(name: 'missing_data')
  List<String> get missingData => throw _privateConstructorUsedError;
  List<String> get hypotheses => throw _privateConstructorUsedError;
  Map<String, String> get units => throw _privateConstructorUsedError;
  String get warning => throw _privateConstructorUsedError;

  /// Serializes this IrrigationEstimate to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IrrigationEstimate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IrrigationEstimateCopyWith<IrrigationEstimate> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IrrigationEstimateCopyWith<$Res> {
  factory $IrrigationEstimateCopyWith(
    IrrigationEstimate value,
    $Res Function(IrrigationEstimate) then,
  ) = _$IrrigationEstimateCopyWithImpl<$Res, IrrigationEstimate>;
  @useResult
  $Res call({
    @JsonKey(name: 'etc_mm_per_day') double etcMmPerDay,
    @JsonKey(name: 'net_need_mm') double netNeedMm,
    @JsonKey(name: 'gross_need_mm') double? grossNeedMm,
    @JsonKey(name: 'volume_m3') double? volumeM3,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'missing_data') List<String> missingData,
    List<String> hypotheses,
    Map<String, String> units,
    String warning,
  });
}

/// @nodoc
class _$IrrigationEstimateCopyWithImpl<$Res, $Val extends IrrigationEstimate>
    implements $IrrigationEstimateCopyWith<$Res> {
  _$IrrigationEstimateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IrrigationEstimate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? etcMmPerDay = null,
    Object? netNeedMm = null,
    Object? grossNeedMm = freezed,
    Object? volumeM3 = freezed,
    Object? areaHa = freezed,
    Object? missingData = null,
    Object? hypotheses = null,
    Object? units = null,
    Object? warning = null,
  }) {
    return _then(
      _value.copyWith(
            etcMmPerDay: null == etcMmPerDay
                ? _value.etcMmPerDay
                : etcMmPerDay // ignore: cast_nullable_to_non_nullable
                      as double,
            netNeedMm: null == netNeedMm
                ? _value.netNeedMm
                : netNeedMm // ignore: cast_nullable_to_non_nullable
                      as double,
            grossNeedMm: freezed == grossNeedMm
                ? _value.grossNeedMm
                : grossNeedMm // ignore: cast_nullable_to_non_nullable
                      as double?,
            volumeM3: freezed == volumeM3
                ? _value.volumeM3
                : volumeM3 // ignore: cast_nullable_to_non_nullable
                      as double?,
            areaHa: freezed == areaHa
                ? _value.areaHa
                : areaHa // ignore: cast_nullable_to_non_nullable
                      as double?,
            missingData: null == missingData
                ? _value.missingData
                : missingData // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            hypotheses: null == hypotheses
                ? _value.hypotheses
                : hypotheses // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            units: null == units
                ? _value.units
                : units // ignore: cast_nullable_to_non_nullable
                      as Map<String, String>,
            warning: null == warning
                ? _value.warning
                : warning // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$IrrigationEstimateImplCopyWith<$Res>
    implements $IrrigationEstimateCopyWith<$Res> {
  factory _$$IrrigationEstimateImplCopyWith(
    _$IrrigationEstimateImpl value,
    $Res Function(_$IrrigationEstimateImpl) then,
  ) = __$$IrrigationEstimateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'etc_mm_per_day') double etcMmPerDay,
    @JsonKey(name: 'net_need_mm') double netNeedMm,
    @JsonKey(name: 'gross_need_mm') double? grossNeedMm,
    @JsonKey(name: 'volume_m3') double? volumeM3,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'missing_data') List<String> missingData,
    List<String> hypotheses,
    Map<String, String> units,
    String warning,
  });
}

/// @nodoc
class __$$IrrigationEstimateImplCopyWithImpl<$Res>
    extends _$IrrigationEstimateCopyWithImpl<$Res, _$IrrigationEstimateImpl>
    implements _$$IrrigationEstimateImplCopyWith<$Res> {
  __$$IrrigationEstimateImplCopyWithImpl(
    _$IrrigationEstimateImpl _value,
    $Res Function(_$IrrigationEstimateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of IrrigationEstimate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? etcMmPerDay = null,
    Object? netNeedMm = null,
    Object? grossNeedMm = freezed,
    Object? volumeM3 = freezed,
    Object? areaHa = freezed,
    Object? missingData = null,
    Object? hypotheses = null,
    Object? units = null,
    Object? warning = null,
  }) {
    return _then(
      _$IrrigationEstimateImpl(
        etcMmPerDay: null == etcMmPerDay
            ? _value.etcMmPerDay
            : etcMmPerDay // ignore: cast_nullable_to_non_nullable
                  as double,
        netNeedMm: null == netNeedMm
            ? _value.netNeedMm
            : netNeedMm // ignore: cast_nullable_to_non_nullable
                  as double,
        grossNeedMm: freezed == grossNeedMm
            ? _value.grossNeedMm
            : grossNeedMm // ignore: cast_nullable_to_non_nullable
                  as double?,
        volumeM3: freezed == volumeM3
            ? _value.volumeM3
            : volumeM3 // ignore: cast_nullable_to_non_nullable
                  as double?,
        areaHa: freezed == areaHa
            ? _value.areaHa
            : areaHa // ignore: cast_nullable_to_non_nullable
                  as double?,
        missingData: null == missingData
            ? _value._missingData
            : missingData // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        hypotheses: null == hypotheses
            ? _value._hypotheses
            : hypotheses // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        units: null == units
            ? _value._units
            : units // ignore: cast_nullable_to_non_nullable
                  as Map<String, String>,
        warning: null == warning
            ? _value.warning
            : warning // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$IrrigationEstimateImpl implements _IrrigationEstimate {
  const _$IrrigationEstimateImpl({
    @JsonKey(name: 'etc_mm_per_day') required this.etcMmPerDay,
    @JsonKey(name: 'net_need_mm') required this.netNeedMm,
    @JsonKey(name: 'gross_need_mm') this.grossNeedMm,
    @JsonKey(name: 'volume_m3') this.volumeM3,
    @JsonKey(name: 'area_ha') this.areaHa,
    @JsonKey(name: 'missing_data')
    final List<String> missingData = const <String>[],
    final List<String> hypotheses = const <String>[],
    required final Map<String, String> units,
    required this.warning,
  }) : _missingData = missingData,
       _hypotheses = hypotheses,
       _units = units;

  factory _$IrrigationEstimateImpl.fromJson(Map<String, dynamic> json) =>
      _$$IrrigationEstimateImplFromJson(json);

  @override
  @JsonKey(name: 'etc_mm_per_day')
  final double etcMmPerDay;
  @override
  @JsonKey(name: 'net_need_mm')
  final double netNeedMm;
  @override
  @JsonKey(name: 'gross_need_mm')
  final double? grossNeedMm;
  @override
  @JsonKey(name: 'volume_m3')
  final double? volumeM3;
  @override
  @JsonKey(name: 'area_ha')
  final double? areaHa;
  final List<String> _missingData;
  @override
  @JsonKey(name: 'missing_data')
  List<String> get missingData {
    if (_missingData is EqualUnmodifiableListView) return _missingData;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_missingData);
  }

  final List<String> _hypotheses;
  @override
  @JsonKey()
  List<String> get hypotheses {
    if (_hypotheses is EqualUnmodifiableListView) return _hypotheses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_hypotheses);
  }

  final Map<String, String> _units;
  @override
  Map<String, String> get units {
    if (_units is EqualUnmodifiableMapView) return _units;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_units);
  }

  @override
  final String warning;

  @override
  String toString() {
    return 'IrrigationEstimate(etcMmPerDay: $etcMmPerDay, netNeedMm: $netNeedMm, grossNeedMm: $grossNeedMm, volumeM3: $volumeM3, areaHa: $areaHa, missingData: $missingData, hypotheses: $hypotheses, units: $units, warning: $warning)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IrrigationEstimateImpl &&
            (identical(other.etcMmPerDay, etcMmPerDay) ||
                other.etcMmPerDay == etcMmPerDay) &&
            (identical(other.netNeedMm, netNeedMm) ||
                other.netNeedMm == netNeedMm) &&
            (identical(other.grossNeedMm, grossNeedMm) ||
                other.grossNeedMm == grossNeedMm) &&
            (identical(other.volumeM3, volumeM3) ||
                other.volumeM3 == volumeM3) &&
            (identical(other.areaHa, areaHa) || other.areaHa == areaHa) &&
            const DeepCollectionEquality().equals(
              other._missingData,
              _missingData,
            ) &&
            const DeepCollectionEquality().equals(
              other._hypotheses,
              _hypotheses,
            ) &&
            const DeepCollectionEquality().equals(other._units, _units) &&
            (identical(other.warning, warning) || other.warning == warning));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    etcMmPerDay,
    netNeedMm,
    grossNeedMm,
    volumeM3,
    areaHa,
    const DeepCollectionEquality().hash(_missingData),
    const DeepCollectionEquality().hash(_hypotheses),
    const DeepCollectionEquality().hash(_units),
    warning,
  );

  /// Create a copy of IrrigationEstimate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IrrigationEstimateImplCopyWith<_$IrrigationEstimateImpl> get copyWith =>
      __$$IrrigationEstimateImplCopyWithImpl<_$IrrigationEstimateImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$IrrigationEstimateImplToJson(this);
  }
}

abstract class _IrrigationEstimate implements IrrigationEstimate {
  const factory _IrrigationEstimate({
    @JsonKey(name: 'etc_mm_per_day') required final double etcMmPerDay,
    @JsonKey(name: 'net_need_mm') required final double netNeedMm,
    @JsonKey(name: 'gross_need_mm') final double? grossNeedMm,
    @JsonKey(name: 'volume_m3') final double? volumeM3,
    @JsonKey(name: 'area_ha') final double? areaHa,
    @JsonKey(name: 'missing_data') final List<String> missingData,
    final List<String> hypotheses,
    required final Map<String, String> units,
    required final String warning,
  }) = _$IrrigationEstimateImpl;

  factory _IrrigationEstimate.fromJson(Map<String, dynamic> json) =
      _$IrrigationEstimateImpl.fromJson;

  @override
  @JsonKey(name: 'etc_mm_per_day')
  double get etcMmPerDay;
  @override
  @JsonKey(name: 'net_need_mm')
  double get netNeedMm;
  @override
  @JsonKey(name: 'gross_need_mm')
  double? get grossNeedMm;
  @override
  @JsonKey(name: 'volume_m3')
  double? get volumeM3;
  @override
  @JsonKey(name: 'area_ha')
  double? get areaHa;
  @override
  @JsonKey(name: 'missing_data')
  List<String> get missingData;
  @override
  List<String> get hypotheses;
  @override
  Map<String, String> get units;
  @override
  String get warning;

  /// Create a copy of IrrigationEstimate
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IrrigationEstimateImplCopyWith<_$IrrigationEstimateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
