// common/models/auth_session.dart
import 'package:vida_building_app/common/models/app_user.dart';

class AuthSession {
  const AuthSession({
    required this.user,
    required this.tokenType,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    this.expiresIn,
    this.isGenPass = false,
  });

  final AppUser user;
  final String tokenType;
  final String accessToken;
  final String refreshToken;
  final int? expiresIn;
  final DateTime expiresAt; // batas sesi (≈ masa berlaku refresh token)
  final bool isGenPass; // dari meta; cek artinya ke backend

  String get authorizationHeader => '$tokenType $accessToken';
  bool get isSessionExpired => DateTime.now().isAfter(expiresAt);

  /// Dipakai untuk `data` dari API maupun data yang tersimpan di storage.
  factory AuthSession.fromJson(
    Map<String, dynamic> json, {
    bool isGenPass = false,
  }) => AuthSession(
    user: AppUser.fromJson(json['user'] as Map<String, dynamic>),
    tokenType: json['tokenType'] as String? ?? 'Bearer',
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    expiresIn: (json['expiresIn'] as num?)?.toInt(),
    expiresAt: DateTime.parse(json['expiresAt'] as String).toLocal(),
    isGenPass: isGenPass || json['isGenPass'] == true,
  );

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'tokenType': tokenType,
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    if (expiresIn != null) 'expiresIn': expiresIn,
    'expiresAt': expiresAt.toIso8601String(),
    'isGenPass': isGenPass,
  };
}
