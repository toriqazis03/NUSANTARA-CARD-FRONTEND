class ChangePasswordRequest {
  final String currentPassword;
  final String newPassword;
  final String newPasswordConfirmation;

  ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
    required this.newPasswordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'current_password': currentPassword,
      'new_password': newPassword,
      'new_password_confirmation': newPasswordConfirmation,
    };
  }

  factory ChangePasswordRequest.fromJson(Map<String, dynamic> json) {
    return ChangePasswordRequest(
      currentPassword: json['current_password'] as String,
      newPassword: json['new_password'] as String,
      newPasswordConfirmation: json['new_password_confirmation'] as String,
    );
  }

  ChangePasswordRequest copyWith({
    String? currentPassword,
    String? newPassword,
    String? newPasswordConfirmation,
  }) {
    return ChangePasswordRequest(
      currentPassword: currentPassword ?? this.currentPassword,
      newPassword: newPassword ?? this.newPassword,
      newPasswordConfirmation: newPasswordConfirmation ?? this.newPasswordConfirmation,
    );
  }

  @override
  String toString() {
    return 'ChangePasswordRequest(currentPassword: [HIDDEN], newPassword: [HIDDEN], newPasswordConfirmation: [HIDDEN])';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChangePasswordRequest &&
        other.currentPassword == currentPassword &&
        other.newPassword == newPassword &&
        other.newPasswordConfirmation == newPasswordConfirmation;
  }

  @override
  int get hashCode {
    return currentPassword.hashCode ^ newPassword.hashCode ^ newPasswordConfirmation.hashCode;
  }
}