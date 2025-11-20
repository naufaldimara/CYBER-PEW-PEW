class User {
  final String id;
  final String email;
  final String password; // In real app, this should be hashed
  final String role; // 'admin' atau 'user'
  final String name;
  final String phone;

  User({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
    required this.name,
    required this.phone,
  });

  // Convert to JSON untuk penyimpanan/API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'katasandi': password,
      'role': role,
      'name': name,
      'phone': phone,
    };
  }

  // Buat objek dari JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['id'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      password: (json['password'] ?? json['katasandi'] ?? '').toString(),
      role: (json['role'] ?? 'user').toString(),
      name: (json['name'] ?? json['email'] ?? '').toString(),
      phone: (json['phone'] ?? json['phoneNumber'] ?? '').toString(),
    );
  }
}
