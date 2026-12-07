import 'package:freezed_annotation/freezed_annotation.dart';

part 'dto.freezed.dart';
part 'dto.g.dart';

@freezed
class UserAccount with _$UserAccount {
  const factory UserAccount({
    required String id,
    @JsonKey(name: 'full_name') required String fullName,
    String? email,
    @Default(false) @JsonKey(name: 'email_verified') bool emailVerified,
    String? phone,
    required String locale,
    required String status,
    @Default(<String>[]) List<String> roles,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _UserAccount;

  factory UserAccount.fromJson(Map<String, dynamic> json) =>
      _$UserAccountFromJson(json);
}

@freezed
class AuthTokens with _$AuthTokens {
  const factory AuthTokens({
    @JsonKey(name: 'access_token') required String accessToken,
    @JsonKey(name: 'refresh_token') required String refreshToken,
    @JsonKey(name: 'session_id') required String sessionId,
  }) = _AuthTokens;

  factory AuthTokens.fromJson(Map<String, dynamic> json) =>
      _$AuthTokensFromJson(json);
}
