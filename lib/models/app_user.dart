import 'package:safesound/utils/constants.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? profileImageUrl;
  final String? pairedWith; // uid of paired user
  final String? pairingCode;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.profileImageUrl,
    this.pairedWith,
    this.pairingCode,
    required this.createdAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map, String uid) {
    return AppUser(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] == 'guardian' ? UserRole.guardian : UserRole.elder,
      profileImageUrl: map['profileImageUrl'],
      pairedWith: map['pairedWith'],
      pairingCode: map['pairingCode'],
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role == UserRole.guardian ? 'guardian' : 'elder',
      'profileImageUrl': profileImageUrl,
      'pairedWith': pairedWith,
      'pairingCode': pairingCode,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? profileImageUrl,
    String? pairedWith,
    String? pairingCode,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      pairedWith: pairedWith ?? this.pairedWith,
      pairingCode: pairingCode ?? this.pairingCode,
      createdAt: createdAt,
    );
  }
}
