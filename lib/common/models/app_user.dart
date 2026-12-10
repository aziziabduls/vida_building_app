// common/models/app_user.dart
import 'package:vida_building_app/common/extension/string_x.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.hasPassword,
    required this.isGoogleLinked,
    required this.createdAt,
    this.phone,
    this.avatarUrl,
    this.emailVerifiedAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatarUrl;
  final String role; // contoh: "participant"
  final bool hasPassword;
  final bool isGoogleLinked;
  final DateTime? emailVerifiedAt;
  final DateTime createdAt;

  bool get isEmailVerified => emailVerifiedAt != null;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    fullName: json['fullName'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: (json['phone'] as String?).nullIfEmpty,
    avatarUrl: (json['avatarUrl'] as String?).nullIfEmpty,
    role: json['role'] as String? ?? '',
    hasPassword: json['hasPassword'] as bool? ?? false,
    isGoogleLinked: json['isGoogleLinked'] as bool? ?? false,
    emailVerifiedAt: _date(json['emailVerifiedAt']),
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'avatarUrl': avatarUrl,
    'role': role,
    'hasPassword': hasPassword,
    'isGoogleLinked': isGoogleLinked,
    'emailVerifiedAt': emailVerifiedAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;
