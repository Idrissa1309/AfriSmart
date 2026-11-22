// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'health_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

HealthSource _$HealthSourceFromJson(Map<String, dynamic> json) {
  return _HealthSource.fromJson(json);
}

/// @nodoc
mixin _$HealthSource {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get publisher => throw _privateConstructorUsedError;
  String? get url => throw _privateConstructorUsedError;
  String get kind => throw _privateConstructorUsedError;

  /// Serializes this HealthSource to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HealthSource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HealthSourceCopyWith<HealthSource> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HealthSourceCopyWith<$Res> {
  factory $HealthSourceCopyWith(
    HealthSource value,
    $Res Function(HealthSource) then,
  ) = _$HealthSourceCopyWithImpl<$Res, HealthSource>;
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
class _$HealthSourceCopyWithImpl<$Res, $Val extends HealthSource>
    implements $HealthSourceCopyWith<$Res> {
  _$HealthSourceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HealthSource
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
abstract class _$$HealthSourceImplCopyWith<$Res>
    implements $HealthSourceCopyWith<$Res> {
  factory _$$HealthSourceImplCopyWith(
    _$HealthSourceImpl value,
    $Res Function(_$HealthSourceImpl) then,
  ) = __$$HealthSourceImplCopyWithImpl<$Res>;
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
class __$$HealthSourceImplCopyWithImpl<$Res>
    extends _$HealthSourceCopyWithImpl<$Res, _$HealthSourceImpl>
    implements _$$HealthSourceImplCopyWith<$Res> {
  __$$HealthSourceImplCopyWithImpl(
    _$HealthSourceImpl _value,
    $Res Function(_$HealthSourceImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of HealthSource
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
      _$HealthSourceImpl(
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
class _$HealthSourceImpl implements _HealthSource {
  const _$HealthSourceImpl({
    required this.id,
    required this.title,
    required this.publisher,
    this.url,
    required this.kind,
  });

  factory _$HealthSourceImpl.fromJson(Map<String, dynamic> json) =>
      _$$HealthSourceImplFromJson(json);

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
    return 'HealthSource(id: $id, title: $title, publisher: $publisher, url: $url, kind: $kind)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HealthSourceImpl &&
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

  /// Create a copy of HealthSource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HealthSourceImplCopyWith<_$HealthSourceImpl> get copyWith =>
      __$$HealthSourceImplCopyWithImpl<_$HealthSourceImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HealthSourceImplToJson(this);
  }
}

abstract class _HealthSource implements HealthSource {
  const factory _HealthSource({
    required final String id,
    required final String title,
    required final String publisher,
    final String? url,
    required final String kind,
  }) = _$HealthSourceImpl;

  factory _HealthSource.fromJson(Map<String, dynamic> json) =
      _$HealthSourceImpl.fromJson;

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

  /// Create a copy of HealthSource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HealthSourceImplCopyWith<_$HealthSourceImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HealthDisease _$HealthDiseaseFromJson(Map<String, dynamic> json) {
  return _HealthDisease.fromJson(json);
}

/// @nodoc
mixin _$HealthDisease {
  String get slug => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  String get summary => throw _privateConstructorUsedError;
  List<String> get symptoms => throw _privateConstructorUsedError;
  @JsonKey(name: 'warning_signs')
  List<String> get warningSigns => throw _privateConstructorUsedError;
  List<String> get prevention => throw _privateConstructorUsedError;
  String? get nutrition => throw _privateConstructorUsedError;
  List<HealthSource> get sources => throw _privateConstructorUsedError;
  @JsonKey(name: 'reviewed_at')
  DateTime? get reviewedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'next_revision_date')
  DateTime? get nextRevisionDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'published_at')
  DateTime? get publishedAt => throw _privateConstructorUsedError;

  /// Serializes this HealthDisease to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HealthDisease
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HealthDiseaseCopyWith<HealthDisease> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HealthDiseaseCopyWith<$Res> {
  factory $HealthDiseaseCopyWith(
    HealthDisease value,
    $Res Function(HealthDisease) then,
  ) = _$HealthDiseaseCopyWithImpl<$Res, HealthDisease>;
  @useResult
  $Res call({
    String slug,
    String title,
    String category,
    String summary,
    List<String> symptoms,
    @JsonKey(name: 'warning_signs') List<String> warningSigns,
    List<String> prevention,
    String? nutrition,
    List<HealthSource> sources,
    @JsonKey(name: 'reviewed_at') DateTime? reviewedAt,
    @JsonKey(name: 'next_revision_date') DateTime? nextRevisionDate,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
  });
}

/// @nodoc
class _$HealthDiseaseCopyWithImpl<$Res, $Val extends HealthDisease>
    implements $HealthDiseaseCopyWith<$Res> {
  _$HealthDiseaseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HealthDisease
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? slug = null,
    Object? title = null,
    Object? category = null,
    Object? summary = null,
    Object? symptoms = null,
    Object? warningSigns = null,
    Object? prevention = null,
    Object? nutrition = freezed,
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
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            summary: null == summary
                ? _value.summary
                : summary // ignore: cast_nullable_to_non_nullable
                      as String,
            symptoms: null == symptoms
                ? _value.symptoms
                : symptoms // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            warningSigns: null == warningSigns
                ? _value.warningSigns
                : warningSigns // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            prevention: null == prevention
                ? _value.prevention
                : prevention // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            nutrition: freezed == nutrition
                ? _value.nutrition
                : nutrition // ignore: cast_nullable_to_non_nullable
                      as String?,
            sources: null == sources
                ? _value.sources
                : sources // ignore: cast_nullable_to_non_nullable
                      as List<HealthSource>,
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
abstract class _$$HealthDiseaseImplCopyWith<$Res>
    implements $HealthDiseaseCopyWith<$Res> {
  factory _$$HealthDiseaseImplCopyWith(
    _$HealthDiseaseImpl value,
    $Res Function(_$HealthDiseaseImpl) then,
  ) = __$$HealthDiseaseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String slug,
    String title,
    String category,
    String summary,
    List<String> symptoms,
    @JsonKey(name: 'warning_signs') List<String> warningSigns,
    List<String> prevention,
    String? nutrition,
    List<HealthSource> sources,
    @JsonKey(name: 'reviewed_at') DateTime? reviewedAt,
    @JsonKey(name: 'next_revision_date') DateTime? nextRevisionDate,
    @JsonKey(name: 'published_at') DateTime? publishedAt,
  });
}

/// @nodoc
class __$$HealthDiseaseImplCopyWithImpl<$Res>
    extends _$HealthDiseaseCopyWithImpl<$Res, _$HealthDiseaseImpl>
    implements _$$HealthDiseaseImplCopyWith<$Res> {
  __$$HealthDiseaseImplCopyWithImpl(
    _$HealthDiseaseImpl _value,
    $Res Function(_$HealthDiseaseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of HealthDisease
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? slug = null,
    Object? title = null,
    Object? category = null,
    Object? summary = null,
    Object? symptoms = null,
    Object? warningSigns = null,
    Object? prevention = null,
    Object? nutrition = freezed,
    Object? sources = null,
    Object? reviewedAt = freezed,
    Object? nextRevisionDate = freezed,
    Object? publishedAt = freezed,
  }) {
    return _then(
      _$HealthDiseaseImpl(
        slug: null == slug
            ? _value.slug
            : slug // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        summary: null == summary
            ? _value.summary
            : summary // ignore: cast_nullable_to_non_nullable
                  as String,
        symptoms: null == symptoms
            ? _value._symptoms
            : symptoms // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        warningSigns: null == warningSigns
            ? _value._warningSigns
            : warningSigns // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        prevention: null == prevention
            ? _value._prevention
            : prevention // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        nutrition: freezed == nutrition
            ? _value.nutrition
            : nutrition // ignore: cast_nullable_to_non_nullable
                  as String?,
        sources: null == sources
            ? _value._sources
            : sources // ignore: cast_nullable_to_non_nullable
                  as List<HealthSource>,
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
class _$HealthDiseaseImpl implements _HealthDisease {
  const _$HealthDiseaseImpl({
    required this.slug,
    required this.title,
    required this.category,
    required this.summary,
    final List<String> symptoms = const <String>[],
    @JsonKey(name: 'warning_signs')
    final List<String> warningSigns = const <String>[],
    final List<String> prevention = const <String>[],
    this.nutrition,
    final List<HealthSource> sources = const <HealthSource>[],
    @JsonKey(name: 'reviewed_at') this.reviewedAt,
    @JsonKey(name: 'next_revision_date') this.nextRevisionDate,
    @JsonKey(name: 'published_at') this.publishedAt,
  }) : _symptoms = symptoms,
       _warningSigns = warningSigns,
       _prevention = prevention,
       _sources = sources;

  factory _$HealthDiseaseImpl.fromJson(Map<String, dynamic> json) =>
      _$$HealthDiseaseImplFromJson(json);

  @override
  final String slug;
  @override
  final String title;
  @override
  final String category;
  @override
  final String summary;
  final List<String> _symptoms;
  @override
  @JsonKey()
  List<String> get symptoms {
    if (_symptoms is EqualUnmodifiableListView) return _symptoms;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_symptoms);
  }

  final List<String> _warningSigns;
  @override
  @JsonKey(name: 'warning_signs')
  List<String> get warningSigns {
    if (_warningSigns is EqualUnmodifiableListView) return _warningSigns;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_warningSigns);
  }

  final List<String> _prevention;
  @override
  @JsonKey()
  List<String> get prevention {
    if (_prevention is EqualUnmodifiableListView) return _prevention;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_prevention);
  }

  @override
  final String? nutrition;
  final List<HealthSource> _sources;
  @override
  @JsonKey()
  List<HealthSource> get sources {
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
    return 'HealthDisease(slug: $slug, title: $title, category: $category, summary: $summary, symptoms: $symptoms, warningSigns: $warningSigns, prevention: $prevention, nutrition: $nutrition, sources: $sources, reviewedAt: $reviewedAt, nextRevisionDate: $nextRevisionDate, publishedAt: $publishedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HealthDiseaseImpl &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            const DeepCollectionEquality().equals(other._symptoms, _symptoms) &&
            const DeepCollectionEquality().equals(
              other._warningSigns,
              _warningSigns,
            ) &&
            const DeepCollectionEquality().equals(
              other._prevention,
              _prevention,
            ) &&
            (identical(other.nutrition, nutrition) ||
                other.nutrition == nutrition) &&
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
  int get hashCode => Object.hash(
    runtimeType,
    slug,
    title,
    category,
    summary,
    const DeepCollectionEquality().hash(_symptoms),
    const DeepCollectionEquality().hash(_warningSigns),
    const DeepCollectionEquality().hash(_prevention),
    nutrition,
    const DeepCollectionEquality().hash(_sources),
    reviewedAt,
    nextRevisionDate,
    publishedAt,
  );

  /// Create a copy of HealthDisease
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HealthDiseaseImplCopyWith<_$HealthDiseaseImpl> get copyWith =>
      __$$HealthDiseaseImplCopyWithImpl<_$HealthDiseaseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$HealthDiseaseImplToJson(this);
  }
}

abstract class _HealthDisease implements HealthDisease {
  const factory _HealthDisease({
    required final String slug,
    required final String title,
    required final String category,
    required final String summary,
    final List<String> symptoms,
    @JsonKey(name: 'warning_signs') final List<String> warningSigns,
    final List<String> prevention,
    final String? nutrition,
    final List<HealthSource> sources,
    @JsonKey(name: 'reviewed_at') final DateTime? reviewedAt,
    @JsonKey(name: 'next_revision_date') final DateTime? nextRevisionDate,
    @JsonKey(name: 'published_at') final DateTime? publishedAt,
  }) = _$HealthDiseaseImpl;

  factory _HealthDisease.fromJson(Map<String, dynamic> json) =
      _$HealthDiseaseImpl.fromJson;

  @override
  String get slug;
  @override
  String get title;
  @override
  String get category;
  @override
  String get summary;
  @override
  List<String> get symptoms;
  @override
  @JsonKey(name: 'warning_signs')
  List<String> get warningSigns;
  @override
  List<String> get prevention;
  @override
  String? get nutrition;
  @override
  List<HealthSource> get sources;
  @override
  @JsonKey(name: 'reviewed_at')
  DateTime? get reviewedAt;
  @override
  @JsonKey(name: 'next_revision_date')
  DateTime? get nextRevisionDate;
  @override
  @JsonKey(name: 'published_at')
  DateTime? get publishedAt;

  /// Create a copy of HealthDisease
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HealthDiseaseImplCopyWith<_$HealthDiseaseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

EmergencyContact _$EmergencyContactFromJson(Map<String, dynamic> json) {
  return _EmergencyContact.fromJson(json);
}

/// @nodoc
mixin _$EmergencyContact {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  String? get region => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'sort_order')
  int get sortOrder => throw _privateConstructorUsedError;

  /// Serializes this EmergencyContact to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EmergencyContact
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EmergencyContactCopyWith<EmergencyContact> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EmergencyContactCopyWith<$Res> {
  factory $EmergencyContactCopyWith(
    EmergencyContact value,
    $Res Function(EmergencyContact) then,
  ) = _$EmergencyContactCopyWithImpl<$Res, EmergencyContact>;
  @useResult
  $Res call({
    String id,
    String name,
    String phone,
    String category,
    String? region,
    String? description,
    @JsonKey(name: 'sort_order') int sortOrder,
  });
}

/// @nodoc
class _$EmergencyContactCopyWithImpl<$Res, $Val extends EmergencyContact>
    implements $EmergencyContactCopyWith<$Res> {
  _$EmergencyContactCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EmergencyContact
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? phone = null,
    Object? category = null,
    Object? region = freezed,
    Object? description = freezed,
    Object? sortOrder = null,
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
            phone: null == phone
                ? _value.phone
                : phone // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            region: freezed == region
                ? _value.region
                : region // ignore: cast_nullable_to_non_nullable
                      as String?,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            sortOrder: null == sortOrder
                ? _value.sortOrder
                : sortOrder // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EmergencyContactImplCopyWith<$Res>
    implements $EmergencyContactCopyWith<$Res> {
  factory _$$EmergencyContactImplCopyWith(
    _$EmergencyContactImpl value,
    $Res Function(_$EmergencyContactImpl) then,
  ) = __$$EmergencyContactImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String phone,
    String category,
    String? region,
    String? description,
    @JsonKey(name: 'sort_order') int sortOrder,
  });
}

/// @nodoc
class __$$EmergencyContactImplCopyWithImpl<$Res>
    extends _$EmergencyContactCopyWithImpl<$Res, _$EmergencyContactImpl>
    implements _$$EmergencyContactImplCopyWith<$Res> {
  __$$EmergencyContactImplCopyWithImpl(
    _$EmergencyContactImpl _value,
    $Res Function(_$EmergencyContactImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of EmergencyContact
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? phone = null,
    Object? category = null,
    Object? region = freezed,
    Object? description = freezed,
    Object? sortOrder = null,
  }) {
    return _then(
      _$EmergencyContactImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        phone: null == phone
            ? _value.phone
            : phone // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        region: freezed == region
            ? _value.region
            : region // ignore: cast_nullable_to_non_nullable
                  as String?,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        sortOrder: null == sortOrder
            ? _value.sortOrder
            : sortOrder // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$EmergencyContactImpl implements _EmergencyContact {
  const _$EmergencyContactImpl({
    required this.id,
    required this.name,
    required this.phone,
    required this.category,
    this.region,
    this.description,
    @JsonKey(name: 'sort_order') required this.sortOrder,
  });

  factory _$EmergencyContactImpl.fromJson(Map<String, dynamic> json) =>
      _$$EmergencyContactImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String phone;
  @override
  final String category;
  @override
  final String? region;
  @override
  final String? description;
  @override
  @JsonKey(name: 'sort_order')
  final int sortOrder;

  @override
  String toString() {
    return 'EmergencyContact(id: $id, name: $name, phone: $phone, category: $category, region: $region, description: $description, sortOrder: $sortOrder)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EmergencyContactImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.region, region) || other.region == region) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    phone,
    category,
    region,
    description,
    sortOrder,
  );

  /// Create a copy of EmergencyContact
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EmergencyContactImplCopyWith<_$EmergencyContactImpl> get copyWith =>
      __$$EmergencyContactImplCopyWithImpl<_$EmergencyContactImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$EmergencyContactImplToJson(this);
  }
}

abstract class _EmergencyContact implements EmergencyContact {
  const factory _EmergencyContact({
    required final String id,
    required final String name,
    required final String phone,
    required final String category,
    final String? region,
    final String? description,
    @JsonKey(name: 'sort_order') required final int sortOrder,
  }) = _$EmergencyContactImpl;

  factory _EmergencyContact.fromJson(Map<String, dynamic> json) =
      _$EmergencyContactImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get phone;
  @override
  String get category;
  @override
  String? get region;
  @override
  String? get description;
  @override
  @JsonKey(name: 'sort_order')
  int get sortOrder;

  /// Create a copy of EmergencyContact
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EmergencyContactImplCopyWith<_$EmergencyContactImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

HealthPreferences _$HealthPreferencesFromJson(Map<String, dynamic> json) {
  return _HealthPreferences.fromJson(json);
}

/// @nodoc
mixin _$HealthPreferences {
  String get language => throw _privateConstructorUsedError;
  String get currency => throw _privateConstructorUsedError;
  @JsonKey(name: 'units_profile')
  String get unitsProfile => throw _privateConstructorUsedError;
  @JsonKey(name: 'date_format')
  String get dateFormat => throw _privateConstructorUsedError;
  @JsonKey(name: 'health_tracking_consent')
  bool get healthTrackingConsent => throw _privateConstructorUsedError;

  /// Serializes this HealthPreferences to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of HealthPreferences
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HealthPreferencesCopyWith<HealthPreferences> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HealthPreferencesCopyWith<$Res> {
  factory $HealthPreferencesCopyWith(
    HealthPreferences value,
    $Res Function(HealthPreferences) then,
  ) = _$HealthPreferencesCopyWithImpl<$Res, HealthPreferences>;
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
class _$HealthPreferencesCopyWithImpl<$Res, $Val extends HealthPreferences>
    implements $HealthPreferencesCopyWith<$Res> {
  _$HealthPreferencesCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HealthPreferences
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
abstract class _$$HealthPreferencesImplCopyWith<$Res>
    implements $HealthPreferencesCopyWith<$Res> {
  factory _$$HealthPreferencesImplCopyWith(
    _$HealthPreferencesImpl value,
    $Res Function(_$HealthPreferencesImpl) then,
  ) = __$$HealthPreferencesImplCopyWithImpl<$Res>;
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
class __$$HealthPreferencesImplCopyWithImpl<$Res>
    extends _$HealthPreferencesCopyWithImpl<$Res, _$HealthPreferencesImpl>
    implements _$$HealthPreferencesImplCopyWith<$Res> {
  __$$HealthPreferencesImplCopyWithImpl(
    _$HealthPreferencesImpl _value,
    $Res Function(_$HealthPreferencesImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of HealthPreferences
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
      _$HealthPreferencesImpl(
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
class _$HealthPreferencesImpl implements _HealthPreferences {
  const _$HealthPreferencesImpl({
    required this.language,
    required this.currency,
    @JsonKey(name: 'units_profile') required this.unitsProfile,
    @JsonKey(name: 'date_format') required this.dateFormat,
    @JsonKey(name: 'health_tracking_consent')
    this.healthTrackingConsent = false,
  });

  factory _$HealthPreferencesImpl.fromJson(Map<String, dynamic> json) =>
      _$$HealthPreferencesImplFromJson(json);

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
    return 'HealthPreferences(language: $language, currency: $currency, unitsProfile: $unitsProfile, dateFormat: $dateFormat, healthTrackingConsent: $healthTrackingConsent)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HealthPreferencesImpl &&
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

  /// Create a copy of HealthPreferences
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HealthPreferencesImplCopyWith<_$HealthPreferencesImpl> get copyWith =>
      __$$HealthPreferencesImplCopyWithImpl<_$HealthPreferencesImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$HealthPreferencesImplToJson(this);
  }
}

abstract class _HealthPreferences implements HealthPreferences {
  const factory _HealthPreferences({
    required final String language,
    required final String currency,
    @JsonKey(name: 'units_profile') required final String unitsProfile,
    @JsonKey(name: 'date_format') required final String dateFormat,
    @JsonKey(name: 'health_tracking_consent') final bool healthTrackingConsent,
  }) = _$HealthPreferencesImpl;

  factory _HealthPreferences.fromJson(Map<String, dynamic> json) =
      _$HealthPreferencesImpl.fromJson;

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

  /// Create a copy of HealthPreferences
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HealthPreferencesImplCopyWith<_$HealthPreferencesImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PersonalNote _$PersonalNoteFromJson(Map<String, dynamic> json) {
  return _PersonalNote.fromJson(json);
}

/// @nodoc
mixin _$PersonalNote {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'recorded_at')
  String get recordedAt => throw _privateConstructorUsedError;
  String? get title => throw _privateConstructorUsedError;
  String get body => throw _privateConstructorUsedError;

  /// Serializes this PersonalNote to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PersonalNote
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PersonalNoteCopyWith<PersonalNote> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PersonalNoteCopyWith<$Res> {
  factory $PersonalNoteCopyWith(
    PersonalNote value,
    $Res Function(PersonalNote) then,
  ) = _$PersonalNoteCopyWithImpl<$Res, PersonalNote>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'recorded_at') String recordedAt,
    String? title,
    String body,
  });
}

/// @nodoc
class _$PersonalNoteCopyWithImpl<$Res, $Val extends PersonalNote>
    implements $PersonalNoteCopyWith<$Res> {
  _$PersonalNoteCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PersonalNote
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? recordedAt = null,
    Object? title = freezed,
    Object? body = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            recordedAt: null == recordedAt
                ? _value.recordedAt
                : recordedAt // ignore: cast_nullable_to_non_nullable
                      as String,
            title: freezed == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String?,
            body: null == body
                ? _value.body
                : body // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PersonalNoteImplCopyWith<$Res>
    implements $PersonalNoteCopyWith<$Res> {
  factory _$$PersonalNoteImplCopyWith(
    _$PersonalNoteImpl value,
    $Res Function(_$PersonalNoteImpl) then,
  ) = __$$PersonalNoteImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'recorded_at') String recordedAt,
    String? title,
    String body,
  });
}

/// @nodoc
class __$$PersonalNoteImplCopyWithImpl<$Res>
    extends _$PersonalNoteCopyWithImpl<$Res, _$PersonalNoteImpl>
    implements _$$PersonalNoteImplCopyWith<$Res> {
  __$$PersonalNoteImplCopyWithImpl(
    _$PersonalNoteImpl _value,
    $Res Function(_$PersonalNoteImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PersonalNote
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? recordedAt = null,
    Object? title = freezed,
    Object? body = null,
  }) {
    return _then(
      _$PersonalNoteImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        recordedAt: null == recordedAt
            ? _value.recordedAt
            : recordedAt // ignore: cast_nullable_to_non_nullable
                  as String,
        title: freezed == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        body: null == body
            ? _value.body
            : body // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PersonalNoteImpl implements _PersonalNote {
  const _$PersonalNoteImpl({
    required this.id,
    @JsonKey(name: 'recorded_at') required this.recordedAt,
    this.title,
    required this.body,
  });

  factory _$PersonalNoteImpl.fromJson(Map<String, dynamic> json) =>
      _$$PersonalNoteImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'recorded_at')
  final String recordedAt;
  @override
  final String? title;
  @override
  final String body;

  @override
  String toString() {
    return 'PersonalNote(id: $id, recordedAt: $recordedAt, title: $title, body: $body)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PersonalNoteImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.recordedAt, recordedAt) ||
                other.recordedAt == recordedAt) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.body, body) || other.body == body));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, recordedAt, title, body);

  /// Create a copy of PersonalNote
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PersonalNoteImplCopyWith<_$PersonalNoteImpl> get copyWith =>
      __$$PersonalNoteImplCopyWithImpl<_$PersonalNoteImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PersonalNoteImplToJson(this);
  }
}

abstract class _PersonalNote implements PersonalNote {
  const factory _PersonalNote({
    required final String id,
    @JsonKey(name: 'recorded_at') required final String recordedAt,
    final String? title,
    required final String body,
  }) = _$PersonalNoteImpl;

  factory _PersonalNote.fromJson(Map<String, dynamic> json) =
      _$PersonalNoteImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'recorded_at')
  String get recordedAt;
  @override
  String? get title;
  @override
  String get body;

  /// Create a copy of PersonalNote
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PersonalNoteImplCopyWith<_$PersonalNoteImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PersonalMeasurement _$PersonalMeasurementFromJson(Map<String, dynamic> json) {
  return _PersonalMeasurement.fromJson(json);
}

/// @nodoc
mixin _$PersonalMeasurement {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'measured_at')
  String get measuredAt => throw _privateConstructorUsedError;
  String get metric => throw _privateConstructorUsedError;
  double get value => throw _privateConstructorUsedError;
  String get unit => throw _privateConstructorUsedError;

  /// Serializes this PersonalMeasurement to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PersonalMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PersonalMeasurementCopyWith<PersonalMeasurement> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PersonalMeasurementCopyWith<$Res> {
  factory $PersonalMeasurementCopyWith(
    PersonalMeasurement value,
    $Res Function(PersonalMeasurement) then,
  ) = _$PersonalMeasurementCopyWithImpl<$Res, PersonalMeasurement>;
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'measured_at') String measuredAt,
    String metric,
    double value,
    String unit,
  });
}

/// @nodoc
class _$PersonalMeasurementCopyWithImpl<$Res, $Val extends PersonalMeasurement>
    implements $PersonalMeasurementCopyWith<$Res> {
  _$PersonalMeasurementCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PersonalMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? measuredAt = null,
    Object? metric = null,
    Object? value = null,
    Object? unit = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            measuredAt: null == measuredAt
                ? _value.measuredAt
                : measuredAt // ignore: cast_nullable_to_non_nullable
                      as String,
            metric: null == metric
                ? _value.metric
                : metric // ignore: cast_nullable_to_non_nullable
                      as String,
            value: null == value
                ? _value.value
                : value // ignore: cast_nullable_to_non_nullable
                      as double,
            unit: null == unit
                ? _value.unit
                : unit // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PersonalMeasurementImplCopyWith<$Res>
    implements $PersonalMeasurementCopyWith<$Res> {
  factory _$$PersonalMeasurementImplCopyWith(
    _$PersonalMeasurementImpl value,
    $Res Function(_$PersonalMeasurementImpl) then,
  ) = __$$PersonalMeasurementImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(name: 'measured_at') String measuredAt,
    String metric,
    double value,
    String unit,
  });
}

/// @nodoc
class __$$PersonalMeasurementImplCopyWithImpl<$Res>
    extends _$PersonalMeasurementCopyWithImpl<$Res, _$PersonalMeasurementImpl>
    implements _$$PersonalMeasurementImplCopyWith<$Res> {
  __$$PersonalMeasurementImplCopyWithImpl(
    _$PersonalMeasurementImpl _value,
    $Res Function(_$PersonalMeasurementImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PersonalMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? measuredAt = null,
    Object? metric = null,
    Object? value = null,
    Object? unit = null,
  }) {
    return _then(
      _$PersonalMeasurementImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        measuredAt: null == measuredAt
            ? _value.measuredAt
            : measuredAt // ignore: cast_nullable_to_non_nullable
                  as String,
        metric: null == metric
            ? _value.metric
            : metric // ignore: cast_nullable_to_non_nullable
                  as String,
        value: null == value
            ? _value.value
            : value // ignore: cast_nullable_to_non_nullable
                  as double,
        unit: null == unit
            ? _value.unit
            : unit // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PersonalMeasurementImpl implements _PersonalMeasurement {
  const _$PersonalMeasurementImpl({
    required this.id,
    @JsonKey(name: 'measured_at') required this.measuredAt,
    required this.metric,
    required this.value,
    required this.unit,
  });

  factory _$PersonalMeasurementImpl.fromJson(Map<String, dynamic> json) =>
      _$$PersonalMeasurementImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'measured_at')
  final String measuredAt;
  @override
  final String metric;
  @override
  final double value;
  @override
  final String unit;

  @override
  String toString() {
    return 'PersonalMeasurement(id: $id, measuredAt: $measuredAt, metric: $metric, value: $value, unit: $unit)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PersonalMeasurementImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.measuredAt, measuredAt) ||
                other.measuredAt == measuredAt) &&
            (identical(other.metric, metric) || other.metric == metric) &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.unit, unit) || other.unit == unit));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, measuredAt, metric, value, unit);

  /// Create a copy of PersonalMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PersonalMeasurementImplCopyWith<_$PersonalMeasurementImpl> get copyWith =>
      __$$PersonalMeasurementImplCopyWithImpl<_$PersonalMeasurementImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PersonalMeasurementImplToJson(this);
  }
}

abstract class _PersonalMeasurement implements PersonalMeasurement {
  const factory _PersonalMeasurement({
    required final String id,
    @JsonKey(name: 'measured_at') required final String measuredAt,
    required final String metric,
    required final double value,
    required final String unit,
  }) = _$PersonalMeasurementImpl;

  factory _PersonalMeasurement.fromJson(Map<String, dynamic> json) =
      _$PersonalMeasurementImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'measured_at')
  String get measuredAt;
  @override
  String get metric;
  @override
  double get value;
  @override
  String get unit;

  /// Create a copy of PersonalMeasurement
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PersonalMeasurementImplCopyWith<_$PersonalMeasurementImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
