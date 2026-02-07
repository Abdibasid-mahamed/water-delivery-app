class UserModel {
  final String id;
  final String fullname;
  final String email;
  final String phone;
  final String address;
  final String role;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.fullname,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      fullname: json['fullname'] ?? 'Unknown',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      role: json['role'] ?? 'user',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
