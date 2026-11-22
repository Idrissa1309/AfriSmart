// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'botany_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

BotanicalSource _$BotanicalSourceFromJson(Map<String, dynamic> json) {
  return _BotanicalSource.fromJson(json);
}

/// @nodoc
mixin _$BotanicalSource {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get publisher => throw _privateConstructorUsedError;
  String? get url => throw _privateConstructorUsedError;
  String get kind => throw _privateConstructorUsedError;

  /// Serializes this BotanicalSource to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BotanicalSource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BotanicalSourceCopyWith<BotanicalSource> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BotanicalSourceCopyWith<$Res> {
  factory $BotanicalSourceCopyWith(
    BotanicalSource value,
    $Res Function(BotanicalSource) then,
  ) = _$BotanicalSourceCopyWithImpl<$Res, BotanicalSource>;
  @useResult
  $Res call({
    String id,
    String title,
    String publisher,
    String? url,
    String kind,
  });
}

/// @nodoc
class _$BotanicalSourceCopyWithImpl<$Res, $Val extends BotanicalSource>
    implements $BotanicalSourceCopyWith<$Res> {
  _$BotanicalSourceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BotanicalSource
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? publisher = null,
    Object? url = freezed,
    Object? kind = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            publisher: null == publisher
                ? _value.publisher
                : publisher // ignore: cast_nullable_to_non_nullable
                      as String,
            url: freezed == url
                ? _value.url
                : url // ignore: cast_nullable_to_non_nullable
                      as String?,
            kind: null == kind
                ? _value.kind
                : kind // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$BotanicalSourceImplCopyWith<$Res>
    implements $BotanicalSourceCopyWith<$Res> {
  factory _$$BotanicalSourceImplCopyWith(
    _$BotanicalSourceImpl value,
    $Res Function(_$BotanicalSourceImpl) then,
  ) = __$$BotanicalSourceImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String publisher,
    String? url,
    String kind,
  });
}

/// @nodoc
class __$$BotanicalSourceImplCopyWithImpl<$Res>
    extends _$BotanicalSourceCopyWithImpl<$Res, _$BotanicalSourceImpl>
    implements _$$BotanicalSourceImplCopyWith<$Res> {
  __$$BotanicalSourceImplCopyWithImpl(
    _$BotanicalSourceImpl _value,
    $Res Function(_$BotanicalSourceImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BotanicalSource
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? publisher = null,
    Object? url = freezed,
    Object? kind = null,
  }) {
    return _then(
      _$BotanicalSourceImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        publisher: null == publisher
            ? _value.publisher
            : publisher // ignore: cast_nullable_to_non_nullable
                  as String,
        url: freezed == url
            ? _value.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String?,
        kind: null == kind
            ? _value.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$BotanicalSourceImpl implements _BotanicalSource {
  const _$BotanicalSourceImpl({
    required this.id,
    required this.title,
    required this.publisher,
    this.url,
    required this.kind,
  });

  factory _$BotanicalSourceImpl.fromJson(Map<String, dynamic> json) =>
      _$$BotanicalSourceImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String publisher;
  @override
  final String? url;
  @override
  final String kind;

  @override
  String toString() {
    return 'BotanicalSource(id: $id, title: $title, publisher: $publisher, url: $url, kind: $kind)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BotanicalSourceImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.publisher, publisher) ||
                other.publisher == publisher) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.kind, kind) || other.kind == kind));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, publisher, url, kind);

  /// Create a copy of BotanicalSource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BotanicalSourceImplCopyWith<_$BotanicalSourceImpl> get copyWith =>
      __$$BotanicalSourceImplCopyWithImpl<_$BotanicalSourceImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$BotanicalSourceImplToJson(this);
  }
}

abstract class _BotanicalSource implements BotanicalSource {
  const factory _BotanicalSource({
    required final String id,
    required final String title,
    required final String publisher,
    final String? url,
    required final String kind,
  }) = _$BotanicalSourceImpl;

  factory _BotanicalSource.fromJson(Map<String, dynamic> json) =
      _$BotanicalSourceImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get publisher;
  @override
  String? get url;
  @override
  String get kind;

  /// Create a copy of BotanicalSource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BotanicalSourceImplCopyWith<_$BotanicalSourceImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PlantBenefit _$PlantBenefitFromJson(Map<String, dynamic> json) {
  return _PlantBenefit.fromJson(json);
}

/// @nodoc
mixin _$PlantBenefit {
  String get label => throw _privateConstructorUsedError;
  String get level => throw _privateConstructorUsedError;

  /// Serializes this PlantBenefit to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PlantBenefit
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PlantBenefitCopyWith<PlantBenefit> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlantBenefitCopyWith<$Res> {
  factory $PlantBenefitCopyWith(
    PlantBenefit value,
    $Res Function(PlantBenefit) then,
  ) = _$PlantBenefitCopyWithImpl<$Res, PlantBenefit>;
  @useResult
  $Res call({String label, String level});
}

/// @nodoc
class _$PlantBenefitCopyWithImpl<$Res, $Val extends PlantBenefit>
    implements $PlantBenefitCopyWith<$Res> {
  _$PlantBenefitCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PlantBenefit
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? label = null, Object? level = null}) {
    return _then(
      _value.copyWith(
            label: null == label
                ? _value.label
                : label // ignore: cast_nullable_to_non_nullable
                      as String,
            level: null == level
                ? _value.level
                : level // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PlantBenefitImplCopyWith<$Res>
    implements $PlantBenefitCopyWith<$Res> {
  factory _$$PlantBenefitImplCopyWith(
    _$PlantBenefitImpl value,
    $Res Function(_$PlantBenefitImpl) then,
  ) = __$$PlantBenefitImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String label, String level});
}

/// @nodoc
class __$$PlantBenefitImplCopyWithImpl<$Res>
    extends _$PlantBenefitCopyWithImpl<$Res, _$PlantBenefitImpl>
    implements _$$PlantBenefitImplCopyWith<$Res> {
  __$$PlantBenefitImplCopyWithImpl(
    _$PlantBenefitImpl _value,
    $Res Function(_$PlantBenefitImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PlantBenefit
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? label = null, Object? level = null}) {
    return _then(
      _$PlantBenefitImpl(
        label: null == label
            ? _value.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        level: null == level
            ? _value.level
            : level // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PlantBenefitImpl implements _PlantBenefit {
  const _$PlantBenefitImpl({required this.label, required this.level});

  factory _$PlantBenefitImpl.fromJson(Map<String, dynamic> json) =>
      _$$PlantBenefitImplFromJson(json);

  @override
  final String label;
  @override
  final String level;

  @override
  String toString() {
    return 'PlantBenefit(label: $label, level: $level)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlantBenefitImpl &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.level, level) || other.level == level));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, label, level);

  /// Create a copy of PlantBenefit
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlantBenefitImplCopyWith<_$PlantBenefitImpl> get copyWith =>
      __$$PlantBenefitImplCopyWithImpl<_$PlantBenefitImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PlantBenefitImplToJson(this);
  }
}

abstract class _PlantBenefit implements PlantBenefit {
  const factory _PlantBenefit({
    required final String label,
    required final String level,
  }) = _$PlantBenefitImpl;

  factory _PlantBenefit.fromJson(Map<String, dynamic> json) =
      _$PlantBenefitImpl.fromJson;

  @override
  String get label;
  @override
  String get level;

  /// Create a copy of PlantBenefit
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlantBenefitImplCopyWith<_$PlantBenefitImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PlantPreparation _$PlantPreparationFromJson(Map<String, dynamic> json) {
  return _PlantPreparation.fromJson(json);
}

/// @nodoc
mixin _$PlantPreparation {
  String get name => throw _privateConstructorUsedError;
  String get kind => throw _privateConstructorUsedError;
  List<String> get ingredients => throw _privateConstructorUsedError;
  List<String> get steps => throw _privateConstructorUsedError;

  /// Serializes this PlantPreparation to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PlantPreparation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PlantPreparationCopyWith<PlantPreparation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlantPreparationCopyWith<$Res> {
  factory $PlantPreparationCopyWith(
    PlantPreparation value,
    $Res Function(PlantPreparation) then,
  ) = _$PlantPreparationCopyWithImpl<$Res, PlantPreparation>;
  @useResult
  $Res call({
    String name,
    String kind,
    List<String> ingredients,
    List<String> steps,
  });
}

/// @nodoc
class _$PlantPreparationCopyWithImpl<$Res, $Val extends PlantPreparation>
    implements $PlantPreparationCopyWith<$Res> {
  _$PlantPreparationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PlantPreparation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? kind = null,
    Object? ingredients = null,
    Object? steps = null,
  }) {
    return _then(
      _value.copyWith(
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            kind: null == kind
                ? _value.kind
                : kind // ignore: cast_nullable_to_non_nullable
                      as String,
            ingredients: null == ingredients
                ? _value.ingredients
                : ingredients // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            steps: null == steps
                ? _value.steps
                : steps // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PlantPreparationImplCopyWith<$Res>
    implements $PlantPreparationCopyWith<$Res> {
  factory _$$PlantPreparationImplCopyWith(
    _$PlantPreparationImpl value,
    $Res Function(_$PlantPreparationImpl) then,
  ) = __$$PlantPreparationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String name,
    String kind,
    List<String> ingredients,
    List<String> steps,
  });
}

/// @nodoc
class __$$PlantPreparationImplCopyWithImpl<$Res>
    extends _$PlantPreparationCopyWithImpl<$Res, _$PlantPreparationImpl>
    implements _$$PlantPreparationImplCopyWith<$Res> {
  __$$PlantPreparationImplCopyWithImpl(
    _$PlantPreparationImpl _value,
    $Res Function(_$PlantPreparationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PlantPreparation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? kind = null,
    Object? ingredients = null,
    Object? steps = null,
  }) {
    return _then(
      _$PlantPreparationImpl(
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        kind: null == kind
            ? _value.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as String,
        ingredients: null == ingredients
            ? _value._ingredients
            : ingredients // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        steps: null == steps
            ? _value._steps
            : steps // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PlantPreparationImpl implements _PlantPreparation {
  const _$PlantPreparationImpl({
    required this.name,
    required this.kind,
    final List<String> ingredients = const <String>[],
    final List<String> steps = const <String>[],
  }) : _ingredients = ingredients,
       _steps = steps;

  factory _$PlantPreparationImpl.fromJson(Map<String, dynamic> json) =>
      _$$PlantPreparationImplFromJson(json);

  @override
  final String name;
  @override
  final String kind;
  final List<String> _ingredients;
  @override
  @JsonKey()
  List<String> get ingredients {
    if (_ingredients is EqualUnmodifiableListView) return _ingredients;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ingredients);
  }

  final List<String> _steps;
  @override
  @JsonKey()
  List<String> get steps {
    if (_steps is EqualUnmodifiableListView) return _steps;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_steps);
  }

  @override
  String toString() {
    return 'PlantPreparation(name: $name, kind: $kind, ingredients: $ingredients, steps: $steps)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlantPreparationImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.kind, kind) || other.kind == kind) &&
            const DeepCollectionEquality().equals(
              other._ingredients,
              _ingredients,
            ) &&
            const DeepCollectionEquality().equals(other._steps, _steps));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    name,
    kind,
    const DeepCollectionEquality().hash(_ingredients),
    const DeepCollectionEquality().hash(_steps),
  );

  /// Create a copy of PlantPreparation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlantPreparationImplCopyWith<_$PlantPreparationImpl> get copyWith =>
      __$$PlantPreparationImplCopyWithImpl<_$PlantPreparationImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PlantPreparationImplToJson(this);
  }
}

abstract class _PlantPreparation implements PlantPreparation {
  const factory _PlantPreparation({
    required final String name,
    required final String kind,
    final List<String> ingredients,
    final List<String> steps,
  }) = _$PlantPreparationImpl;

  factory _PlantPreparation.fromJson(Map<String, dynamic> json) =
      _$PlantPreparationImpl.fromJson;

  @override
  String get name;
  @override
  String get kind;
  @override
  List<String> get ingredients;
  @override
  List<String> get steps;

  /// Create a copy of PlantPreparation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlantPreparationImplCopyWith<_$PlantPreparationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

BotanicalPlant _$BotanicalPlantFromJson(Map<String, dynamic> json) {
  return _BotanicalPlant.fromJson(json);
}

/// @nodoc
mixin _$BotanicalPlant {
  String get slug => throw _privateConstructorUsedError;
  @JsonKey(name: 'scientific_name')
  String get scientificName => throw _privateConstructorUsedError;
  @JsonKey(name: 'common_name')
  String? get commonName => throw _privateConstructorUsedError;
  String? get family => throw _privateConstructorUsedError;
  @JsonKey(name: 'name_wolof')
  String? get nameWolof => throw _privateConstructorUsedError;
  @JsonKey(name: 'name_pulaar')
  String? get namePulaar => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  String? get region => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String? get habitat => throw _privateConstructorUsedError;
  List<PlantBenefit> get benefits => throw _privateConstructorUsedError;
  @JsonKey(name: 'traditional_usages')
  List<String> get traditionalUsages => throw _privateConstructorUsedError;
  List<String> get precautions => throw _privateConstructorUsedError;
  @JsonKey(name: 'safety_established')
  bool get safetyEstablished => throw _privateConstructorUsedError;
  List<PlantPreparation> get preparations => throw _privateConstructorUsedError;
  List<BotanicalSource> get sources => throw _privateConstructorUsedError;
  @JsonKey(name: 'reviewed_at')
  DateTime? get reviewedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'next_revision_date')
  DateTime? get nextRevisionDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'published_at')
  DateTime? get publishedAt => throw _privateConstructorUsedError;

  /// Serializes this BotanicalPlant to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BotanicalPlant
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BotanicalPlantCopyWith<BotanicalPlant> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BotanicalPlantCopyWith<$Res> {
  factory $BotanicalPlantCopyWith(
    BotanicalPlant value,
    $Res Function(BotanicalPlant) then,
  ) = _$BotanicalPlantCopyWithImpl<$Res, BotanicalPlant>;
  @useResult
  $Res call({
    String slug,
    @JsonKey(name: 'scientific_name') String scientificName,
    @JsonKey(name: 'common_name') String? commonName,
    String? family,
    @JsonKey(name: 'name_wolof') String? nameWolof,
    @JsonKey(name: 'name_pulaar') String? namePulaar,
    String category,
    String? region,
    String description,
    String? habitat,
    List<PlantBenefit> benefits,
    @JsonKey(name: 'traditional_usages') List<String> traditionalUsages,
    List<String> precautions,
    @JsonKey(name: 'safety_established') bool safetyEstablished,
    List<PlantPreparation> preparations,
    List<BotanicalSource> sources,
    @JsonKey(name: 'reviewed_at') DateTime? reviewedAt,
    @JsonKey(name: 'next_revision_date') DateTime? nextRevisionDate,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
  });
}

/// @nodoc
class _$BotanicalPlantCopyWithImpl<$Res, $Val extends BotanicalPlant>
    implements $BotanicalPlantCopyWith<$Res> {
  _$BotanicalPlantCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BotanicalPlant
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? slug = null,
    Object? scientificName = null,
    Object? commonName = freezed,
    Object? family = freezed,
    Object? nameWolof = freezed,
    Object? namePulaar = freezed,
    Object? category = null,
    Object? region = freezed,
    Object? description = null,
    Object? habitat = freezed,
    Object? benefits = null,
    Object? traditionalUsages = null,
    Object? precautions = null,
    Object? safetyEstablished = null,
    Object? preparations = null,
    Object? sources = null,
    Object? reviewedAt = freezed,
    Object? nextRevisionDate = freezed,
    Object? publishedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            slug: null == slug
                ? _value.slug
                : slug // ignore: cast_nullable_to_non_nullable
                      as String,
            scientificName: null == scientificName
                ? _value.scientificName
                : scientificName // ignore: cast_nullable_to_non_nullable
                      as String,
            commonName: freezed == commonName
                ? _value.commonName
                : commonName // ignore: cast_nullable_to_non_nullable
                      as String?,
            family: freezed == family
                ? _value.family
                : family // ignore: cast_nullable_to_non_nullable
                      as String?,
            nameWolof: freezed == nameWolof
                ? _value.nameWolof
                : nameWolof // ignore: cast_nullable_to_non_nullable
                      as String?,
            namePulaar: freezed == namePulaar
                ? _value.namePulaar
                : namePulaar // ignore: cast_nullable_to_non_nullable
                      as String?,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            region: freezed == region
                ? _value.region
                : region // ignore: cast_nullable_to_non_nullable
                      as String?,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            habitat: freezed == habitat
                ? _value.habitat
                : habitat // ignore: cast_nullable_to_non_nullable
                      as String?,
            benefits: null == benefits
                ? _value.benefits
                : benefits // ignore: cast_nullable_to_non_nullable
                      as List<PlantBenefit>,
            traditionalUsages: null == traditionalUsages
                ? _value.traditionalUsages
                : traditionalUsages // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            precautions: null == precautions
                ? _value.precautions
                : precautions // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            safetyEstablished: null == safetyEstablished
                ? _value.safetyEstablished
                : safetyEstablished // ignore: cast_nullable_to_non_nullable
                      as bool,
            preparations: null == preparations
                ? _value.preparations
                : preparations // ignore: cast_nullable_to_non_nullable
                      as List<PlantPreparation>,
            sources: null == sources
                ? _value.sources
                : sources // ignore: cast_nullable_to_non_nullable
                      as List<BotanicalSource>,
            reviewedAt: freezed == reviewedAt
                ? _value.reviewedAt
                : reviewedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            nextRevisionDate: freezed == nextRevisionDate
                ? _value.nextRevisionDate
                : nextRevisionDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            publishedAt: freezed == publishedAt
                ? _value.publishedAt
                : publishedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$BotanicalPlantImplCopyWith<$Res>
    implements $BotanicalPlantCopyWith<$Res> {
  factory _$$BotanicalPlantImplCopyWith(
    _$BotanicalPlantImpl value,
    $Res Function(_$BotanicalPlantImpl) then,
  ) = __$$BotanicalPlantImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String slug,
    @JsonKey(name: 'scientific_name') String scientificName,
    @JsonKey(name: 'common_name') String? commonName,
    String? family,
    @JsonKey(name: 'name_wolof') String? nameWolof,
    @JsonKey(name: 'name_pulaar') String? namePulaar,
    String category,
    String? region,
    String description,
    String? habitat,
    List<PlantBenefit> benefits,
    @JsonKey(name: 'traditional_usages') List<String> traditionalUsages,
    List<String> precautions,
    @JsonKey(name: 'safety_established') bool safetyEstablished,
    List<PlantPreparation> preparations,
    List<BotanicalSource> sources,
    @JsonKey(name: 'reviewed_at') DateTime? reviewedAt,
    @JsonKey(name: 'next_revision_date') DateTime? nextRevisionDate,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
  });
}

/// @nodoc
class __$$BotanicalPlantImplCopyWithImpl<$Res>
    extends _$BotanicalPlantCopyWithImpl<$Res, _$BotanicalPlantImpl>
    implements _$$BotanicalPlantImplCopyWith<$Res> {
  __$$BotanicalPlantImplCopyWithImpl(
    _$BotanicalPlantImpl _value,
    $Res Function(_$BotanicalPlantImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BotanicalPlant
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? slug = null,
    Object? scientificName = null,
    Object? commonName = freezed,
    Object? family = freezed,
    Object? nameWolof = freezed,
    Object? namePulaar = freezed,
    Object? category = null,
    Object? region = freezed,
    Object? description = null,
    Object? habitat = freezed,
    Object? benefits = null,
    Object? traditionalUsages = null,
    Object? precautions = null,
    Object? safetyEstablished = null,
    Object? preparations = null,
    Object? sources = null,
    Object? reviewedAt = freezed,
    Object? nextRevisionDate = freezed,
    Object? publishedAt = freezed,
  }) {
    return _then(
      _$BotanicalPlantImpl(
        slug: null == slug
            ? _value.slug
            : slug // ignore: cast_nullable_to_non_nullable
                  as String,
        scientificName: null == scientificName
            ? _value.scientificName
            : scientificName // ignore: cast_nullable_to_non_nullable
                  as String,
        commonName: freezed == commonName
            ? _value.commonName
            : commonName // ignore: cast_nullable_to_non_nullable
                  as String?,
        family: freezed == family
            ? _value.family
            : family // ignore: cast_nullable_to_non_nullable
                  as String?,
        nameWolof: freezed == nameWolof
            ? _value.nameWolof
            : nameWolof // ignore: cast_nullable_to_non_nullable
                  as String?,
        namePulaar: freezed == namePulaar
            ? _value.namePulaar
            : namePulaar // ignore: cast_nullable_to_non_nullable
                  as String?,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        region: freezed == region
            ? _value.region
            : region // ignore: cast_nullable_to_non_nullable
                  as String?,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        habitat: freezed == habitat
            ? _value.habitat
            : habitat // ignore: cast_nullable_to_non_nullable
                  as String?,
        benefits: null == benefits
            ? _value._benefits
            : benefits // ignore: cast_nullable_to_non_nullable
                  as List<PlantBenefit>,
        traditionalUsages: null == traditionalUsages
            ? _value._traditionalUsages
            : traditionalUsages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        precautions: null == precautions
            ? _value._precautions
            : precautions // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        safetyEstablished: null == safetyEstablished
            ? _value.safetyEstablished
            : safetyEstablished // ignore: cast_nullable_to_non_nullable
                  as bool,
        preparations: null == preparations
            ? _value._preparations
            : preparations // ignore: cast_nullable_to_non_nullable
                  as List<PlantPreparation>,
        sources: null == sources
            ? _value._sources
            : sources // ignore: cast_nullable_to_non_nullable
                  as List<BotanicalSource>,
        reviewedAt: freezed == reviewedAt
            ? _value.reviewedAt
            : reviewedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        nextRevisionDate: freezed == nextRevisionDate
            ? _value.nextRevisionDate
            : nextRevisionDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        publishedAt: freezed == publishedAt
            ? _value.publishedAt
            : publishedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$BotanicalPlantImpl implements _BotanicalPlant {
  const _$BotanicalPlantImpl({
    required this.slug,
    @JsonKey(name: 'scientific_name') required this.scientificName,
    @JsonKey(name: 'common_name') this.commonName,
    this.family,
    @JsonKey(name: 'name_wolof') this.nameWolof,
    @JsonKey(name: 'name_pulaar') this.namePulaar,
    required this.category,
    this.region,
    required this.description,
    this.habitat,
    final List<PlantBenefit> benefits = const <PlantBenefit>[],
    @JsonKey(name: 'traditional_usages')
    final List<String> traditionalUsages = const <String>[],
    final List<String> precautions = const <String>[],
    @JsonKey(name: 'safety_established') this.safetyEstablished = false,
    final List<PlantPreparation> preparations = const <PlantPreparation>[],
    final List<BotanicalSource> sources = const <BotanicalSource>[],
    @JsonKey(name: 'reviewed_at') this.reviewedAt,
    @JsonKey(name: 'next_revision_date') this.nextRevisionDate,
    @JsonKey(name: 'published_at') this.publishedAt,
  }) : _benefits = benefits,
       _traditionalUsages = traditionalUsages,
       _precautions = precautions,
       _preparations = preparations,
       _sources = sources;

  factory _$BotanicalPlantImpl.fromJson(Map<String, dynamic> json) =>
      _$$BotanicalPlantImplFromJson(json);

  @override
  final String slug;
  @override
  @JsonKey(name: 'scientific_name')
  final String scientificName;
  @override
  @JsonKey(name: 'common_name')
  final String? commonName;
  @override
  final String? family;
  @override
  @JsonKey(name: 'name_wolof')
  final String? nameWolof;
  @override
  @JsonKey(name: 'name_pulaar')
  final String? namePulaar;
  @override
  final String category;
  @override
  final String? region;
  @override
  final String description;
  @override
  final String? habitat;
  final List<PlantBenefit> _benefits;
  @override
  @JsonKey()
  List<PlantBenefit> get benefits {
    if (_benefits is EqualUnmodifiableListView) return _benefits;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_benefits);
  }

  final List<String> _traditionalUsages;
  @override
  @JsonKey(name: 'traditional_usages')
  List<String> get traditionalUsages {
    if (_traditionalUsages is EqualUnmodifiableListView)
      return _traditionalUsages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_traditionalUsages);
  }

  final List<String> _precautions;
  @override
  @JsonKey()
  List<String> get precautions {
    if (_precautions is EqualUnmodifiableListView) return _precautions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_precautions);
  }

  @override
  @JsonKey(name: 'safety_established')
  final bool safetyEstablished;
  final List<PlantPreparation> _preparations;
  @override
  @JsonKey()
  List<PlantPreparation> get preparations {
    if (_preparations is EqualUnmodifiableListView) return _preparations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_preparations);
  }

  final List<BotanicalSource> _sources;
  @override
  @JsonKey()
  List<BotanicalSource> get sources {
    if (_sources is EqualUnmodifiableListView) return _sources;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sources);
  }

  @override
  @JsonKey(name: 'reviewed_at')
  final DateTime? reviewedAt;
  @override
  @JsonKey(name: 'next_revision_date')
  final DateTime? nextRevisionDate;
  @override
  @JsonKey(name: 'published_at')
  final DateTime? publishedAt;

  @override
  String toString() {
    return 'BotanicalPlant(slug: $slug, scientificName: $scientificName, commonName: $commonName, family: $family, nameWolof: $nameWolof, namePulaar: $namePulaar, category: $category, region: $region, description: $description, habitat: $habitat, benefits: $benefits, traditionalUsages: $traditionalUsages, precautions: $precautions, safetyEstablished: $safetyEstablished, preparations: $preparations, sources: $sources, reviewedAt: $reviewedAt, nextRevisionDate: $nextRevisionDate, publishedAt: $publishedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BotanicalPlantImpl &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.scientificName, scientificName) ||
                other.scientificName == scientificName) &&
            (identical(other.commonName, commonName) ||
                other.commonName == commonName) &&
            (identical(other.family, family) || other.family == family) &&
            (identical(other.nameWolof, nameWolof) ||
                other.nameWolof == nameWolof) &&
            (identical(other.namePulaar, namePulaar) ||
                other.namePulaar == namePulaar) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.region, region) || other.region == region) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.habitat, habitat) || other.habitat == habitat) &&
            const DeepCollectionEquality().equals(other._benefits, _benefits) &&
            const DeepCollectionEquality().equals(
              other._traditionalUsages,
              _traditionalUsages,
            ) &&
            const DeepCollectionEquality().equals(
              other._precautions,
              _precautions,
            ) &&
            (identical(other.safetyEstablished, safetyEstablished) ||
                other.safetyEstablished == safetyEstablished) &&
            const DeepCollectionEquality().equals(
              other._preparations,
              _preparations,
            ) &&
            const DeepCollectionEquality().equals(other._sources, _sources) &&
            (identical(other.reviewedAt, reviewedAt) ||
                other.reviewedAt == reviewedAt) &&
            (identical(other.nextRevisionDate, nextRevisionDate) ||
                other.nextRevisionDate == nextRevisionDate) &&
            (identical(other.publishedAt, publishedAt) ||
                other.publishedAt == publishedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    slug,
    scientificName,
    commonName,
    family,
    nameWolof,
    namePulaar,
    category,
    region,
    description,
    habitat,
    const DeepCollectionEquality().hash(_benefits),
    const DeepCollectionEquality().hash(_traditionalUsages),
    const DeepCollectionEquality().hash(_precautions),
    safetyEstablished,
    const DeepCollectionEquality().hash(_preparations),
    const DeepCollectionEquality().hash(_sources),
    reviewedAt,
    nextRevisionDate,
    publishedAt,
  ]);

  /// Create a copy of BotanicalPlant
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BotanicalPlantImplCopyWith<_$BotanicalPlantImpl> get copyWith =>
      __$$BotanicalPlantImplCopyWithImpl<_$BotanicalPlantImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$BotanicalPlantImplToJson(this);
  }
}

abstract class _BotanicalPlant implements BotanicalPlant {
  const factory _BotanicalPlant({
    required final String slug,
    @JsonKey(name: 'scientific_name') required final String scientificName,
    @JsonKey(name: 'common_name') final String? commonName,
    final String? family,
    @JsonKey(name: 'name_wolof') final String? nameWolof,
    @JsonKey(name: 'name_pulaar') final String? namePulaar,
    required final String category,
    final String? region,
    required final String description,
    final String? habitat,
    final List<PlantBenefit> benefits,
    @JsonKey(name: 'traditional_usages') final List<String> traditionalUsages,
    final List<String> precautions,
    @JsonKey(name: 'safety_established') final bool safetyEstablished,
    final List<PlantPreparation> preparations,
    final List<BotanicalSource> sources,
    @JsonKey(name: 'reviewed_at') final DateTime? reviewedAt,
    @JsonKey(name: 'next_revision_date') final DateTime? nextRevisionDate,
    @JsonKey(name: 'published_at') final DateTime? publishedAt,
  }) = _$BotanicalPlantImpl;

  factory _BotanicalPlant.fromJson(Map<String, dynamic> json) =
      _$BotanicalPlantImpl.fromJson;

  @override
  String get slug;
  @override
  @JsonKey(name: 'scientific_name')
  String get scientificName;
  @override
  @JsonKey(name: 'common_name')
  String? get commonName;
  @override
  String? get family;
  @override
  @JsonKey(name: 'name_wolof')
  String? get nameWolof;
  @override
  @JsonKey(name: 'name_pulaar')
  String? get namePulaar;
  @override
  String get category;
  @override
  String? get region;
  @override
  String get description;
  @override
  String? get habitat;
  @override
  List<PlantBenefit> get benefits;
  @override
  @JsonKey(name: 'traditional_usages')
  List<String> get traditionalUsages;
  @override
  List<String> get precautions;
  @override
  @JsonKey(name: 'safety_established')
  bool get safetyEstablished;
  @override
  List<PlantPreparation> get preparations;
  @override
  List<BotanicalSource> get sources;
  @override
  @JsonKey(name: 'reviewed_at')
  DateTime? get reviewedAt;
  @override
  @JsonKey(name: 'next_revision_date')
  DateTime? get nextRevisionDate;
  @override
  @JsonKey(name: 'published_at')
  DateTime? get publishedAt;

  /// Create a copy of BotanicalPlant
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BotanicalPlantImplCopyWith<_$BotanicalPlantImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
