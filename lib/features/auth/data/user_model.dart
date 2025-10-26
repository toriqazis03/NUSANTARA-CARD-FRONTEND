import 'package:equatable/equatable.dart';

// Temporarily disable generated code
// part 'user_model.g.dart';

// @JsonSerializable()
class User extends Equatable {
  final int id;
  final String email;
  final String name;
  final String? phone;
  final String? avatar;
  final String role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String>? permissions;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.avatar,
    required this.role,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.permissions,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      email: json['email'] as String,
      name: json['nama'] as String,
      phone: json['nomor_telepon'] as String?,
      avatar: json['avatar'] as String?,
      role: json['role'] as String,
      isActive: json['aktif'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      permissions: (json['permissions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nama': name,
      'nomor_telepon': phone,
      'avatar': avatar,
      'role': role,
      'aktif': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'permissions': permissions,
    };
  }

  User copyWith({
    int? id,
    String? email,
    String? name,
    String? phone,
    String? avatar,
    String? role,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? permissions,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      permissions: permissions ?? this.permissions,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        phone,
        avatar,
        role,
        isActive,
        createdAt,
        updatedAt,
        permissions,
      ];

  @override
  String toString() {
    return 'User{id: $id, email: $email, name: $name, role: $role}';
  }
}