import 'package:equatable/equatable.dart';

// Temporarily disable generated code
// part 'login_request.g.dart';

// @JsonSerializable()
class LoginRequest extends Equatable {
  final String email;
  final String password;
  final bool rememberMe;

  const LoginRequest({
    required this.email,
    required this.password,
    this.rememberMe = false,
  });

  factory LoginRequest.fromJson(Map<String, dynamic> json) {
    return LoginRequest(
      email: json['email'] as String,
      password: json['password'] as String,
      rememberMe: json['rememberMe'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'rememberMe': rememberMe,
    };
  }

  @override
  List<Object?> get props => [email, password, rememberMe];

  @override
  String toString() {
    return 'LoginRequest{email: $email, rememberMe: $rememberMe}';
  }
}