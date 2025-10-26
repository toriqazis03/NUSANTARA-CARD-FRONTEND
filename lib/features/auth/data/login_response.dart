import 'package:equatable/equatable.dart';

import 'user_model.dart';

// Temporarily disable generated code
// part 'login_response.g.dart';

// @JsonSerializable()
class LoginResponse extends Equatable {
  final bool success;
  final String message;
  final LoginData data;

  const LoginResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: LoginData.fromJson(json['data'] as Map<String, dynamic>),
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

  @override
  String toString() {
    return 'LoginResponse{success: $success, message: $message, data: $data}';
  }
}

// @JsonSerializable()
class LoginData extends Equatable {
  final String token;
  final String tokenType;
  final User user;

  const LoginData({
    required this.token,
    required this.tokenType,
    required this.user,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      token: json['token'] as String,
      tokenType: json['token_type'] as String,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'token_type': tokenType,
      'user': user.toJson(),
    };
  }

  @override
  List<Object?> get props => [token, tokenType, user];

  @override
  String toString() {
    return 'LoginData{tokenType: $tokenType, user: $user}';
  }
}