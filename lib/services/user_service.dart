import 'dart:convert';
import '../models/user.dart';
import 'api_service.dart';

class UserService {
  final ApiService _apiService = ApiService();

  Future<List<User>> getUsers() async {
    final response = await _apiService.get('/users');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => User.fromJson(json as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Error al obtener usuarios: ${response.statusCode}');
    }
  }

  Future<User> getUser(int id) async {
    final response = await _apiService.get('/users/$id');
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al obtener usuario: ${response.statusCode}');
    }
  }

  Future<User> createUser(User user) async {
    final response = await _apiService.post('/users', user.toJson());
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al crear usuario: ${response.statusCode}');
    }
  }

  Future<User> updateUser(int id, User user) async {
    final response = await _apiService.put('/users/$id', user.toJson());
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Error al actualizar usuario: ${response.statusCode}');
    }
  }

  Future<void> deleteUser(int id) async {
    final response = await _apiService.delete('/users/$id');
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar usuario: ${response.statusCode}');
    }
  }
}

