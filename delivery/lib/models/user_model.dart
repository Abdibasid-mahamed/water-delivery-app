class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String role;

  final String? password;
  final String? profileImage;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,

    this.password,
    this.profileImage,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['fullname'] ?? json['name'] ?? "No Name",
      email: json['email'] ?? "No Email",
      phone: json['phone'] ?? "No Phone",
      address: json['address'] ?? "No Address",
      role: json['role'] ?? "user",

      password: json['password'],
      profileImage: json['profile_image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullname': name,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      if (password != null) 'password': password,
      if (profileImage != null) 'profile_image': profileImage,
    };
  }
}
