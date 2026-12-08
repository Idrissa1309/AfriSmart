class UserSession {
  final String id;
  final String? deviceInfo;
  final bool rememberMe;
  final DateTime expiresAt;
  final DateTime? revokedAt;
  final DateTime createdAt;

  const UserSession({
    required this.id,
    required this.deviceInfo,
    required this.rememberMe,
    required this.expiresAt,
    required this.revokedAt,
    required this.createdAt,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession(
    id: json['id'] as String,
    deviceInfo: json['device_info'] as String?,
    rememberMe: json['remember_me'] as bool,
    expiresAt: DateTime.parse(json['expires_at'] as String),
    revokedAt: json['revoked_at'] == null
        ? null
        : DateTime.parse(json['revoked_at'] as String),
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  bool isActiveAt(DateTime now) => revokedAt == null && expiresAt.isAfter(now);
}
