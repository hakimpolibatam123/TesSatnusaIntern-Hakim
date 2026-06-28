// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/post.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  Future<List<User>> fetchUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users'));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((user) => User.fromJson(user)).toList();
      } else {
        throw Exception('Gagal memuat data');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }

  // ===== GET POSTS BY USER =====
  Future<List<Post>> fetchPostsByUser(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts?userId=$userId'),
      );
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((post) => Post.fromJson(post)).toList(); // ← return harus ada
      } else {
        throw Exception('Gagal memuat postingan');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }

  // ===== CREATE POST =====
  Future<Post> createPost(Post post) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(post.toJson()),
      );
      if (response.statusCode == 201) {
        return Post.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Gagal menambah postingan');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }

  // ===== UPDATE POST =====
  Future<Post> updatePost(int id, Post post) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/posts/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(post.toJson()),
      );
      if (response.statusCode == 200) {
        return Post.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Gagal mengupdate postingan');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }

  // ===== DELETE POST =====
  Future<void> deletePost(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/posts/$id'),
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Gagal menghapus postingan');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }
}