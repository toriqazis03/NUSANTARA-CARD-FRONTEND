import 'package:equatable/equatable.dart';

class UserStatsResponse extends Equatable {
  final bool success;
  final String message;
  final UserStats data;

  const UserStatsResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory UserStatsResponse.fromJson(Map<String, dynamic> json) {
    return UserStatsResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: UserStats.fromJson(json['data'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.toJson(),
    };
  }

  @override
  List<Object?> get props => [success, message, data];
}

class UserStats extends Equatable {
  final int totalUsers;
  final int activeUsers;
  final int inactiveUsers;
  final List<RoleStats> byRole;

  const UserStats({
    required this.totalUsers,
    required this.activeUsers,
    required this.inactiveUsers,
    required this.byRole,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalUsers: json['total_users'] as int,
      activeUsers: json['active_users'] as int,
      inactiveUsers: json['inactive_users'] as int,
      byRole: (json['by_role'] as List<dynamic>)
          .map((item) => RoleStats.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_users': totalUsers,
      'active_users': activeUsers,
      'inactive_users': inactiveUsers,
      'by_role': byRole.map((role) => role.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [totalUsers, activeUsers, inactiveUsers, byRole];
}

class RoleStats extends Equatable {
  final String role;
  final int count;

  const RoleStats({
    required this.role,
    required this.count,
  });

  factory RoleStats.fromJson(Map<String, dynamic> json) {
    return RoleStats(
      role: json['role'] as String,
      count: json['count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'count': count,
    };
  }

  @override
  List<Object?> get props => [role, count];
}

class RolesResponse extends Equatable {
  final bool success;
  final String message;
  final List<RoleOption> data;

  const RolesResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory RolesResponse.fromJson(Map<String, dynamic> json) {
    return RolesResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: (json['data'] as List<dynamic>)
          .map((item) => RoleOption.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((role) => role.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [success, message, data];
}

class RoleOption extends Equatable {
  final String name;
  final String displayName;

  const RoleOption({
    required this.name,
    required this.displayName,
  });

  factory RoleOption.fromJson(Map<String, dynamic> json) {
    return RoleOption(
      name: json['name'] as String,
      displayName: json['display_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'display_name': displayName,
    };
  }

  @override
  List<Object?> get props => [name, displayName];
}