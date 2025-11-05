class UpdateProfileRequest {
  final String name;
  final String email;
  final String? phone;
  final String? address;

  UpdateProfileRequest({
    required this.name,
    required this.email,
    this.phone,
    this.address,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'name': name,
      'email': email,
    };
    
    if (phone != null && phone!.isNotEmpty) {
      json['phone'] = phone;
    }
    
    if (address != null && address!.isNotEmpty) {
      json['address'] = address;
    }
    
    return json;
  }

  factory UpdateProfileRequest.fromJson(Map<String, dynamic> json) {
    return UpdateProfileRequest(
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
    );
  }

  UpdateProfileRequest copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
  }) {
    return UpdateProfileRequest(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
    );
  }

  @override
  String toString() {
    return 'UpdateProfileRequest(name: $name, email: $email, phone: $phone, address: $address)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UpdateProfileRequest &&
        other.name == name &&
        other.email == email &&
        other.phone == phone &&
        other.address == address;
  }

  @override
  int get hashCode {
    return name.hashCode ^ email.hashCode ^ phone.hashCode ^ address.hashCode;
  }
}