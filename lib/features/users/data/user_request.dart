import 'package:equatable/equatable.dart';

class CreateUserRequest extends Equatable {
  final String nama;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String? nomorTelepon;
  final String role;
  final bool aktif;

  const CreateUserRequest({
    required this.nama,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    this.nomorTelepon,
    required this.role,
    this.aktif = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
      if (nomorTelepon != null) 'nomor_telepon': nomorTelepon,
      'role': role,
      'aktif': aktif,
    };
  }

  @override
  List<Object?> get props => [nama, email, password, passwordConfirmation, nomorTelepon, role, aktif];
}

class UpdateUserRequest extends Equatable {
  final String? nama;
  final String? email;
  final String? password;
  final String? passwordConfirmation;
  final String? nomorTelepon;
  final String? role;
  final bool? aktif;

  const UpdateUserRequest({
    this.nama,
    this.email,
    this.password,
    this.passwordConfirmation,
    this.nomorTelepon,
    this.role,
    this.aktif,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    
    if (nama != null) data['nama'] = nama;
    if (email != null) data['email'] = email;
    if (password != null) data['password'] = password;
    if (passwordConfirmation != null) data['password_confirmation'] = passwordConfirmation;
    if (nomorTelepon != null) data['nomor_telepon'] = nomorTelepon;
    if (role != null) data['role'] = role;
    if (aktif != null) data['aktif'] = aktif;
    
    return data;
  }

  @override
  List<Object?> get props => [nama, email, password, passwordConfirmation, nomorTelepon, role, aktif];
}