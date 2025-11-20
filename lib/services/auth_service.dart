import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class AuthService {
  // Endpoint MockAPI users
  static const String baseUrl = 'https://691edd55bb52a1db22bf746c.mockapi.io/users';

  // Cache lokal agar modul lain (analytics, dsb) bisa pakai ulang
  static List<User> cachedUsers = [];

  Uri _buildUri([String? id]) {
    if (id == null) {
      return Uri.parse(baseUrl);
    }
    return Uri.parse('$baseUrl/$id');
  }

  Future<List<User>> _fetchAllUsers() async {
    final response = await http.get(_buildUri());
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data pengguna (${response.statusCode})');
    }

    final List<dynamic> data = jsonDecode(response.body);
    final users = data.map((item) => User.fromJson(item as Map<String, dynamic>)).toList();
    cachedUsers = users;
    return users;
  }

  Future<List<User>> getAllUsers({bool forceRefresh = false}) async {
    if (!forceRefresh && cachedUsers.isNotEmpty) {
      return cachedUsers;
    }
    return _fetchAllUsers();
  }

  // Login ke MockAPI
  Future<User?> login(String email, String password) async {
    try {
      final users = await _fetchAllUsers();
      final user = users.firstWhere(
        (u) => u.email.trim().toLowerCase() == email.trim().toLowerCase() && u.password == password,
        orElse: () => throw Exception('Email atau kata sandi salah'),
      );
      return user;
    } catch (e) {
      throw Exception('Login gagal: $e');
    }
  }

  // Register pengguna baru ke MockAPI
  Future<User> register(String email, String password, String name, String role, String phone) async {
    try {
      final existingUsers = await getAllUsers(forceRefresh: true);
      final alreadyExists = existingUsers.any(
        (u) => u.email.trim().toLowerCase() == email.trim().toLowerCase(),
      );

      if (alreadyExists) {
        throw Exception('Email sudah terdaftar');
      }

      final response = await http.post(
        _buildUri(),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'katasandi': password,
          'name': name,
          'role': role,
          'phone': phone,
        }),
      );

      if (response.statusCode != 201) {
        throw Exception('Gagal menyimpan data (${response.statusCode})');
      }

      final Map<String, dynamic> json = jsonDecode(response.body);
      final newUser = User.fromJson(json);
      cachedUsers = [...cachedUsers, newUser];
      return newUser;
    } catch (e) {
      throw Exception('Registrasi gagal: $e');
    }
  }

  // Forgot password - sekadar memastikan email ada
  Future<void> forgotPassword(String email) async {
    try {
      final users = await getAllUsers(forceRefresh: true);
      final exists = users.any(
        (u) => u.email.trim().toLowerCase() == email.trim().toLowerCase(),
      );

      if (!exists) {
        throw Exception('Email tidak ditemukan');
      }
      // Di aplikasi nyata, panggil endpoint untuk kirim email reset
      print('Password reset email seharusnya dikirim ke $email');
    } catch (e) {
      throw Exception('Gagal memproses lupa kata sandi: $e');
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      final response = await http.delete(_buildUri(userId));
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Gagal menghapus pengguna (${response.statusCode})');
      }
      cachedUsers = cachedUsers.where((user) => user.id != userId).toList();
    } catch (e) {
      throw Exception('Gagal menghapus pengguna: $e');
    }
  }
}
