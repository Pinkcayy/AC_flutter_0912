import 'dart:convert';
import '../models/user.dart';
import 'api_service.dart';
import 'local_storage_service.dart';

class UserService {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();

  Future<List<User>> getUsers() async {
    // Obtener usuarios de la API
    List<User> apiUsers = [];
    try {
      final response = await _apiService.get('/users');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        apiUsers = data
            .map((json) => User.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // Si falla la API, continuar con usuarios locales
    }

    // Obtener usuarios locales
    final localUsersData = await _localStorage.getLocalUsers();
    final localUsers = localUsersData
        .map((json) => User.fromJson(json as Map<String, dynamic>))
        .toList();

    // Obtener IDs eliminados
    final deletedIds = await _localStorage.getDeletedUserIds();

    // Filtrar usuarios de la API que fueron eliminados localmente
    apiUsers = apiUsers.where((u) => !deletedIds.contains(u.id)).toList();

    // Combinar: usuarios de API + usuarios locales
    // Si un usuario local tiene el mismo ID que uno de la API, usar el local (tiene prioridad)
    final Map<int, User> combinedUsers = {};
    
    // Primero agregar usuarios de la API
    for (var user in apiUsers) {
      combinedUsers[user.id] = user;
    }
    
    // Luego agregar/sobrescribir con usuarios locales
    for (var user in localUsers) {
      combinedUsers[user.id] = user;
    }

    return combinedUsers.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  Future<User> getUser(int id) async {
    // Verificar si fue eliminado
    final deletedIds = await _localStorage.getDeletedUserIds();
    if (deletedIds.contains(id)) {
      throw Exception('Usuario eliminado');
    }

    // Primero buscar en usuarios locales
    final localUsersData = await _localStorage.getLocalUsers();
    try {
      final localUserData = localUsersData.firstWhere(
        (u) => u['id'] == id,
      );
      return User.fromJson(localUserData);
    } catch (e) {
      // Si no está en local, buscar en la API
      final response = await _apiService.get('/users/$id');
      if (response.statusCode == 200) {
        return User.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      } else {
        throw Exception('Error al obtener usuario: ${response.statusCode}');
      }
    }
  }

  Future<User> createUser(User user) async {
    // Asignar ID si no tiene uno válido
    int userId = user.id;
    if (userId == 0) {
      userId = await _localStorage.getNextUserId();
    }

    // Crear usuario con ID asignado
    final newUser = User(
      id: userId,
      email: user.email,
      username: user.username,
      password: user.password,
      name: user.name,
      address: user.address,
      phone: user.phone,
    );

    // Guardar localmente
    await _localStorage.saveLocalUser(newUser.toJson());

    return newUser;
  }

  Future<User> updateUser(int id, User user) async {
    // Actualizar usuario localmente
    final updatedUser = User(
      id: id,
      email: user.email,
      username: user.username,
      password: user.password,
      name: user.name,
      address: user.address,
      phone: user.phone,
    );

    await _localStorage.saveLocalUser(updatedUser.toJson());

    return updatedUser;
  }

  Future<void> deleteUser(int id) async {
    // Eliminar localmente
    await _localStorage.deleteLocalUser(id);
  }
}

