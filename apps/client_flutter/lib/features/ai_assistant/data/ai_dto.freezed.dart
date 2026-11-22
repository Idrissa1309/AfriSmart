// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

DomainInfo _$DomainInfoFromJson(Map<String, dynamic> json) {
  return _DomainInfo.fromJson(json);
}

/// @nodoc
mixin _$DomainInfo {
  String get code => throw _privateConstructorUsedError;
  String get label => throw _privateConstructorUsedError;
  String get scope => throw _privateConstructorUsedError;

  /// Serializes this DomainInfo to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DomainInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DomainInfoCopyWith<DomainInfo> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DomainInfoCopyWith<$Res> {
  factory $DomainInfoCopyWith(
    DomainInfo value,
    $Res Function(DomainInfo) then,
  ) = _$DomainInfoCopyWithImpl<$Res, DomainInfo>;
  @useResult
  $Res call({String code, String label, String scope});
}

/// @nodoc
class _$DomainInfoCopyWithImpl<$Res, $Val extends DomainInfo>
    implements $DomainInfoCopyWith<$Res> {
  _$DomainInfoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DomainInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? code = null, Object? label = null, Object? scope = null}) {
    return _then(
      _value.copyWith(
            code: null == code
                ? _value.code
                : code // ignore: cast_nullable_to_non_nullable
                      as String,
            label: null == label
                ? _value.label
                : label // ignore: cast_nullable_to_non_nullable
                      as String,
            scope: null == scope
                ? _value.scope
                : scope // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DomainInfoImplCopyWith<$Res>
    implements $DomainInfoCopyWith<$Res> {
  factory _$$DomainInfoImplCopyWith(
    _$DomainInfoImpl value,
    $Res Function(_$DomainInfoImpl) then,
  ) = __$$DomainInfoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String code, String label, String scope});
}

/// @nodoc
class __$$DomainInfoImplCopyWithImpl<$Res>
    extends _$DomainInfoCopyWithImpl<$Res, _$DomainInfoImpl>
    implements _$$DomainInfoImplCopyWith<$Res> {
  __$$DomainInfoImplCopyWithImpl(
    _$DomainInfoImpl _value,
    $Res Function(_$DomainInfoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DomainInfo
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? code = null, Object? label = null, Object? scope = null}) {
    return _then(
      _$DomainInfoImpl(
        code: null == code
            ? _value.code
            : code // ignore: cast_nullable_to_non_nullable
                  as String,
        label: null == label
            ? _value.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        scope: null == scope
            ? _value.scope
            : scope // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$DomainInfoImpl implements _DomainInfo {
  const _$DomainInfoImpl({
    required this.code,
    required this.label,
    required this.scope,
  });

  factory _$DomainInfoImpl.fromJson(Map<String, dynamic> json) =>
      _$$DomainInfoImplFromJson(json);

  @override
  final String code;
  @override
  final String label;
  @override
  final String scope;

  @override
  String toString() {
    return 'DomainInfo(code: $code, label: $label, scope: $scope)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DomainInfoImpl &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.scope, scope) || other.scope == scope));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, code, label, scope);

  /// Create a copy of DomainInfo
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DomainInfoImplCopyWith<_$DomainInfoImpl> get copyWith =>
      __$$DomainInfoImplCopyWithImpl<_$DomainInfoImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DomainInfoImplToJson(this);
  }
}

abstract class _DomainInfo implements DomainInfo {
  const factory _DomainInfo({
    required final String code,
    required final String label,
    required final String scope,
  }) = _$DomainInfoImpl;

  factory _DomainInfo.fromJson(Map<String, dynamic> json) =
      _$DomainInfoImpl.fromJson;

  @override
  String get code;
  @override
  String get label;
  @override
  String get scope;

  /// Create a copy of DomainInfo
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DomainInfoImplCopyWith<_$DomainInfoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Citation _$CitationFromJson(Map<String, dynamic> json) {
  return _Citation.fromJson(json);
}

/// @nodoc
mixin _$Citation {
  @JsonKey(name: 'chunk_id')
  String? get chunkId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get section => throw _privateConstructorUsedError;
  @JsonKey(name: 'source_title')
  String get sourceTitle => throw _privateConstructorUsedError;
  @JsonKey(name: 'source_publisher')
  String get sourcePublisher => throw _privateConstructorUsedError;
  @JsonKey(name: 'published_at')
  String? get publishedAt => throw _privateConstructorUsedError;

  /// Serializes this Citation to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Citation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CitationCopyWith<Citation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CitationCopyWith<$Res> {
  factory $CitationCopyWith(Citation value, $Res Function(Citation) then) =
      _$CitationCopyWithImpl<$Res, Citation>;
  @useResult
  $Res call({
    @JsonKey(name: 'chunk_id') String? chunkId,
    String title,
    String section,
    @JsonKey(name: 'source_title') String sourceTitle,
    @JsonKey(name: 'source_publisher') String sourcePublisher,
    @JsonKey(name: 'published_at') String? publishedAt,
  });
}

/// @nodoc
class _$CitationCopyWithImpl<$Res, $Val extends Citation>
    implements $CitationCopyWith<$Res> {
  _$CitationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Citation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chunkId = freezed,
    Object? title = null,
    Object? section = null,
    Object? sourceTitle = null,
    Object? sourcePublisher = null,
    Object? publishedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            chunkId: freezed == chunkId
                ? _value.chunkId
                : chunkId // ignore: cast_nullable_to_non_nullable
                      as String?,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            section: null == section
                ? _value.section
                : section // ignore: cast_nullable_to_non_nullable
                      as String,
            sourceTitle: null == sourceTitle
                ? _value.sourceTitle
                : sourceTitle // ignore: cast_nullable_to_non_nullable
                      as String,
            sourcePublisher: null == sourcePublisher
                ? _value.sourcePublisher
                : sourcePublisher // ignore: cast_nullable_to_non_nullable
                      as String,
            publishedAt: freezed == publishedAt
                ? _value.publishedAt
                : publishedAt // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CitationImplCopyWith<$Res>
    implements $CitationCopyWith<$Res> {
  factory _$$CitationImplCopyWith(
    _$CitationImpl value,
    $Res Function(_$CitationImpl) then,
  ) = __$$CitationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'chunk_id') String? chunkId,
    String title,
    String section,
    @JsonKey(name: 'source_title') String sourceTitle,
    @JsonKey(name: 'source_publisher') String sourcePublisher,
    @JsonKey(name: 'published_at') String? publishedAt,
  });
}

/// @nodoc
class __$$CitationImplCopyWithImpl<$Res>
    extends _$CitationCopyWithImpl<$Res, _$CitationImpl>
    implements _$$CitationImplCopyWith<$Res> {
  __$$CitationImplCopyWithImpl(
    _$CitationImpl _value,
    $Res Function(_$CitationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Citation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? chunkId = freezed,
    Object? title = null,
    Object? section = null,
    Object? sourceTitle = null,
    Object? sourcePublisher = null,
    Object? publishedAt = freezed,
  }) {
    return _then(
      _$CitationImpl(
        chunkId: freezed == chunkId
            ? _value.chunkId
            : chunkId // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        section: null == section
            ? _value.section
            : section // ignore: cast_nullable_to_non_nullable
                  as String,
        sourceTitle: null == sourceTitle
            ? _value.sourceTitle
            : sourceTitle // ignore: cast_nullable_to_non_nullable
                  as String,
        sourcePublisher: null == sourcePublisher
            ? _value.sourcePublisher
            : sourcePublisher // ignore: cast_nullable_to_non_nullable
                  as String,
        publishedAt: freezed == publishedAt
            ? _value.publishedAt
            : publishedAt // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CitationImpl implements _Citation {
  const _$CitationImpl({
    @JsonKey(name: 'chunk_id') this.chunkId,
    required this.title,
    required this.section,
    @JsonKey(name: 'source_title') this.sourceTitle = '',
    @JsonKey(name: 'source_publisher') this.sourcePublisher = '',
    @JsonKey(name: 'published_at') this.publishedAt,
  });

  factory _$CitationImpl.fromJson(Map<String, dynamic> json) =>
      _$$CitationImplFromJson(json);

  @override
  @JsonKey(name: 'chunk_id')
  final String? chunkId;
  @override
  final String title;
  @override
  final String section;
  @override
  @JsonKey(name: 'source_title')
  final String sourceTitle;
  @override
  @JsonKey(name: 'source_publisher')
  final String sourcePublisher;
  @override
  @JsonKey(name: 'published_at')
  final String? publishedAt;

  @override
  String toString() {
    return 'Citation(chunkId: $chunkId, title: $title, section: $section, sourceTitle: $sourceTitle, sourcePublisher: $sourcePublisher, publishedAt: $publishedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CitationImpl &&
            (identical(other.chunkId, chunkId) || other.chunkId == chunkId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.section, section) || other.section == section) &&
            (identical(other.sourceTitle, sourceTitle) ||
                other.sourceTitle == sourceTitle) &&
            (identical(other.sourcePublisher, sourcePublisher) ||
                other.sourcePublisher == sourcePublisher) &&
            (identical(other.publishedAt, publishedAt) ||
                other.publishedAt == publishedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    chunkId,
    title,
    section,
    sourceTitle,
    sourcePublisher,
    publishedAt,
  );

  /// Create a copy of Citation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CitationImplCopyWith<_$CitationImpl> get copyWith =>
      __$$CitationImplCopyWithImpl<_$CitationImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CitationImplToJson(this);
  }
}

abstract class _Citation implements Citation {
  const factory _Citation({
    @JsonKey(name: 'chunk_id') final String? chunkId,
    required final String title,
    required final String section,
    @JsonKey(name: 'source_title') final String sourceTitle,
    @JsonKey(name: 'source_publisher') final String sourcePublisher,
    @JsonKey(name: 'published_at') final String? publishedAt,
  }) = _$CitationImpl;

  factory _Citation.fromJson(Map<String, dynamic> json) =
      _$CitationImpl.fromJson;

  @override
  @JsonKey(name: 'chunk_id')
  String? get chunkId;
  @override
  String get title;
  @override
  String get section;
  @override
  @JsonKey(name: 'source_title')
  String get sourceTitle;
  @override
  @JsonKey(name: 'source_publisher')
  String get sourcePublisher;
  @override
  @JsonKey(name: 'published_at')
  String? get publishedAt;

  /// Create a copy of Citation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CitationImplCopyWith<_$CitationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ChatMessageDto _$ChatMessageDtoFromJson(Map<String, dynamic> json) {
  return _ChatMessageDto.fromJson(json);
}

/// @nodoc
mixin _$ChatMessageDto {
  String get id => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  List<Citation> get citations => throw _privateConstructorUsedError;
  String get createdAt => throw _privateConstructorUsedError;

  /// Serializes this ChatMessageDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChatMessageDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChatMessageDtoCopyWith<ChatMessageDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChatMessageDtoCopyWith<$Res> {
  factory $ChatMessageDtoCopyWith(
    ChatMessageDto value,
    $Res Function(ChatMessageDto) then,
  ) = _$ChatMessageDtoCopyWithImpl<$Res, ChatMessageDto>;
  @useResult
  $Res call({
    String id,
    String role,
    String content,
    List<Citation> citations,
    String createdAt,
  });
}

/// @nodoc
class _$ChatMessageDtoCopyWithImpl<$Res, $Val extends ChatMessageDto>
    implements $ChatMessageDtoCopyWith<$Res> {
  _$ChatMessageDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChatMessageDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? role = null,
    Object? content = null,
    Object? citations = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            role: null == role
                ? _value.role
                : role // ignore: cast_nullable_to_non_nullable
                      as String,
            content: null == content
                ? _value.content
                : content // ignore: cast_nullable_to_non_nullable
                      as String,
            citations: null == citations
                ? _value.citations
                : citations // ignore: cast_nullable_to_non_nullable
                      as List<Citation>,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChatMessageDtoImplCopyWith<$Res>
    implements $ChatMessageDtoCopyWith<$Res> {
  factory _$$ChatMessageDtoImplCopyWith(
    _$ChatMessageDtoImpl value,
    $Res Function(_$ChatMessageDtoImpl) then,
  ) = __$$ChatMessageDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String role,
    String content,
    List<Citation> citations,
    String createdAt,
  });
}

/// @nodoc
class __$$ChatMessageDtoImplCopyWithImpl<$Res>
    extends _$ChatMessageDtoCopyWithImpl<$Res, _$ChatMessageDtoImpl>
    implements _$$ChatMessageDtoImplCopyWith<$Res> {
  __$$ChatMessageDtoImplCopyWithImpl(
    _$ChatMessageDtoImpl _value,
    $Res Function(_$ChatMessageDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChatMessageDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? role = null,
    Object? content = null,
    Object? citations = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$ChatMessageDtoImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        role: null == role
            ? _value.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String,
        content: null == content
            ? _value.content
            : content // ignore: cast_nullable_to_non_nullable
                  as String,
        citations: null == citations
            ? _value._citations
            : citations // ignore: cast_nullable_to_non_nullable
                  as List<Citation>,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ChatMessageDtoImpl implements _ChatMessageDto {
  const _$ChatMessageDtoImpl({
    required this.id,
    required this.role,
    required this.content,
    final List<Citation> citations = const <Citation>[],
    required this.createdAt,
  }) : _citations = citations;

  factory _$ChatMessageDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChatMessageDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String role;
  @override
  final String content;
  final List<Citation> _citations;
  @override
  @JsonKey()
  List<Citation> get citations {
    if (_citations is EqualUnmodifiableListView) return _citations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_citations);
  }

  @override
  final String createdAt;

  @override
  String toString() {
    return 'ChatMessageDto(id: $id, role: $role, content: $content, citations: $citations, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChatMessageDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.content, content) || other.content == content) &&
            const DeepCollectionEquality().equals(
              other._citations,
              _citations,
            ) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    role,
    content,
    const DeepCollectionEquality().hash(_citations),
    createdAt,
  );

  /// Create a copy of ChatMessageDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChatMessageDtoImplCopyWith<_$ChatMessageDtoImpl> get copyWith =>
      __$$ChatMessageDtoImplCopyWithImpl<_$ChatMessageDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ChatMessageDtoImplToJson(this);
  }
}

abstract class _ChatMessageDto implements ChatMessageDto {
  const factory _ChatMessageDto({
    required final String id,
    required final String role,
    required final String content,
    final List<Citation> citations,
    required final String createdAt,
  }) = _$ChatMessageDtoImpl;

  factory _ChatMessageDto.fromJson(Map<String, dynamic> json) =
      _$ChatMessageDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get role;
  @override
  String get content;
  @override
  List<Citation> get citations;
  @override
  String get createdAt;

  /// Create a copy of ChatMessageDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChatMessageDtoImplCopyWith<_$ChatMessageDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ConversationDto _$ConversationDtoFromJson(Map<String, dynamic> json) {
  return _ConversationDto.fromJson(json);
}

/// @nodoc
mixin _$ConversationDto {
  String get id => throw _privateConstructorUsedError;
  String get domain => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get createdAt => throw _privateConstructorUsedError;
  String get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this ConversationDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ConversationDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ConversationDtoCopyWith<ConversationDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationDtoCopyWith<$Res> {
  factory $ConversationDtoCopyWith(
    ConversationDto value,
    $Res Function(ConversationDto) then,
  ) = _$ConversationDtoCopyWithImpl<$Res, ConversationDto>;
  @useResult
  $Res call({
    String id,
    String domain,
    String title,
    String createdAt,
    String updatedAt,
  });
}

/// @nodoc
class _$ConversationDtoCopyWithImpl<$Res, $Val extends ConversationDto>
    implements $ConversationDtoCopyWith<$Res> {
  _$ConversationDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ConversationDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? domain = null,
    Object? title = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            domain: null == domain
                ? _value.domain
                : domain // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as String,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ConversationDtoImplCopyWith<$Res>
    implements $ConversationDtoCopyWith<$Res> {
  factory _$$ConversationDtoImplCopyWith(
    _$ConversationDtoImpl value,
    $Res Function(_$ConversationDtoImpl) then,
  ) = __$$ConversationDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String domain,
    String title,
    String createdAt,
    String updatedAt,
  });
}

/// @nodoc
class __$$ConversationDtoImplCopyWithImpl<$Res>
    extends _$ConversationDtoCopyWithImpl<$Res, _$ConversationDtoImpl>
    implements _$$ConversationDtoImplCopyWith<$Res> {
  __$$ConversationDtoImplCopyWithImpl(
    _$ConversationDtoImpl _value,
    $Res Function(_$ConversationDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ConversationDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? domain = null,
    Object? title = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$ConversationDtoImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        domain: null == domain
            ? _value.domain
            : domain // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as String,
        updatedAt: null == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ConversationDtoImpl implements _ConversationDto {
  const _$ConversationDtoImpl({
    required this.id,
    required this.domain,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  factory _$ConversationDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConversationDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String domain;
  @override
  final String title;
  @override
  final String createdAt;
  @override
  final String updatedAt;

  @override
  String toString() {
    return 'ConversationDto(id: $id, domain: $domain, title: $title, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConversationDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.domain, domain) || other.domain == domain) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, domain, title, createdAt, updatedAt);

  /// Create a copy of ConversationDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConversationDtoImplCopyWith<_$ConversationDtoImpl> get copyWith =>
      __$$ConversationDtoImplCopyWithImpl<_$ConversationDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ConversationDtoImplToJson(this);
  }
}

abstract class _ConversationDto implements ConversationDto {
  const factory _ConversationDto({
    required final String id,
    required final String domain,
    required final String title,
    required final String createdAt,
    required final String updatedAt,
  }) = _$ConversationDtoImpl;

  factory _ConversationDto.fromJson(Map<String, dynamic> json) =
      _$ConversationDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get domain;
  @override
  String get title;
  @override
  String get createdAt;
  @override
  String get updatedAt;

  /// Create a copy of ConversationDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConversationDtoImplCopyWith<_$ConversationDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ConversationDetail _$ConversationDetailFromJson(Map<String, dynamic> json) {
  return _ConversationDetail.fromJson(json);
}

/// @nodoc
mixin _$ConversationDetail {
  ConversationDto get conversation => throw _privateConstructorUsedError;
  List<ChatMessageDto> get messages => throw _privateConstructorUsedError;

  /// Serializes this ConversationDetail to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ConversationDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ConversationDetailCopyWith<ConversationDetail> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ConversationDetailCopyWith<$Res> {
  factory $ConversationDetailCopyWith(
    ConversationDetail value,
    $Res Function(ConversationDetail) then,
  ) = _$ConversationDetailCopyWithImpl<$Res, ConversationDetail>;
  @useResult
  $Res call({ConversationDto conversation, List<ChatMessageDto> messages});

  $ConversationDtoCopyWith<$Res> get conversation;
}

/// @nodoc
class _$ConversationDetailCopyWithImpl<$Res, $Val extends ConversationDetail>
    implements $ConversationDetailCopyWith<$Res> {
  _$ConversationDetailCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ConversationDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? conversation = null, Object? messages = null}) {
    return _then(
      _value.copyWith(
            conversation: null == conversation
                ? _value.conversation
                : conversation // ignore: cast_nullable_to_non_nullable
                      as ConversationDto,
            messages: null == messages
                ? _value.messages
                : messages // ignore: cast_nullable_to_non_nullable
                      as List<ChatMessageDto>,
          )
          as $Val,
    );
  }

  /// Create a copy of ConversationDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ConversationDtoCopyWith<$Res> get conversation {
    return $ConversationDtoCopyWith<$Res>(_value.conversation, (value) {
      return _then(_value.copyWith(conversation: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$ConversationDetailImplCopyWith<$Res>
    implements $ConversationDetailCopyWith<$Res> {
  factory _$$ConversationDetailImplCopyWith(
    _$ConversationDetailImpl value,
    $Res Function(_$ConversationDetailImpl) then,
  ) = __$$ConversationDetailImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({ConversationDto conversation, List<ChatMessageDto> messages});

  @override
  $ConversationDtoCopyWith<$Res> get conversation;
}

/// @nodoc
class __$$ConversationDetailImplCopyWithImpl<$Res>
    extends _$ConversationDetailCopyWithImpl<$Res, _$ConversationDetailImpl>
    implements _$$ConversationDetailImplCopyWith<$Res> {
  __$$ConversationDetailImplCopyWithImpl(
    _$ConversationDetailImpl _value,
    $Res Function(_$ConversationDetailImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ConversationDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? conversation = null, Object? messages = null}) {
    return _then(
      _$ConversationDetailImpl(
        conversation: null == conversation
            ? _value.conversation
            : conversation // ignore: cast_nullable_to_non_nullable
                  as ConversationDto,
        messages: null == messages
            ? _value._messages
            : messages // ignore: cast_nullable_to_non_nullable
                  as List<ChatMessageDto>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ConversationDetailImpl implements _ConversationDetail {
  const _$ConversationDetailImpl({
    required this.conversation,
    final List<ChatMessageDto> messages = const <ChatMessageDto>[],
  }) : _messages = messages;

  factory _$ConversationDetailImpl.fromJson(Map<String, dynamic> json) =>
      _$$ConversationDetailImplFromJson(json);

  @override
  final ConversationDto conversation;
  final List<ChatMessageDto> _messages;
  @override
  @JsonKey()
  List<ChatMessageDto> get messages {
    if (_messages is EqualUnmodifiableListView) return _messages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_messages);
  }

  @override
  String toString() {
    return 'ConversationDetail(conversation: $conversation, messages: $messages)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ConversationDetailImpl &&
            (identical(other.conversation, conversation) ||
                other.conversation == conversation) &&
            const DeepCollectionEquality().equals(other._messages, _messages));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    conversation,
    const DeepCollectionEquality().hash(_messages),
  );

  /// Create a copy of ConversationDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ConversationDetailImplCopyWith<_$ConversationDetailImpl> get copyWith =>
      __$$ConversationDetailImplCopyWithImpl<_$ConversationDetailImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ConversationDetailImplToJson(this);
  }
}

abstract class _ConversationDetail implements ConversationDetail {
  const factory _ConversationDetail({
    required final ConversationDto conversation,
    final List<ChatMessageDto> messages,
  }) = _$ConversationDetailImpl;

  factory _ConversationDetail.fromJson(Map<String, dynamic> json) =
      _$ConversationDetailImpl.fromJson;

  @override
  ConversationDto get conversation;
  @override
  List<ChatMessageDto> get messages;

  /// Create a copy of ConversationDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ConversationDetailImplCopyWith<_$ConversationDetailImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
