class DriverModel {
  final String name;
  final String email;
  final String phone;
  final String city;

  const DriverModel({
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'city': city,
  };

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
    );
  }

  DriverModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? city,
  }) {
    return DriverModel(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
    );
  }
}
