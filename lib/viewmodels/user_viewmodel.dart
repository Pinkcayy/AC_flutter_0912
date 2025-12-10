import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class UserViewModel extends ChangeNotifier {
  final UserService _userService = UserService();

  bool _cargando = false;
  String? _error;
  List<User> _usuarios = [];

  bool get cargando => _cargando;
  String? get error => _error;
  List<User> get usuarios => _usuarios;

  Future<void> fetchUsuarios() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _usuarios = await _userService.getUsers();
      _cargando = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> crearUsuario(User user) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _userService.createUser(user);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar usuarios en segundo plano
      try {
        await fetchUsuarios();
      } catch (e) {
        // Si falla la recarga, no afecta la operación exitosa
      }
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> actualizarUsuario(int id, User user) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _userService.updateUser(id, user);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar usuarios en segundo plano
      try {
        await fetchUsuarios();
      } catch (e) {
        // Si falla la recarga, no afecta la operación exitosa
      }
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> eliminarUsuario(int id) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      await _userService.deleteUser(id);
      _cargando = false;
      _error = null;
      notifyListeners();
      // Recargar usuarios en segundo plano
      try {
        await fetchUsuarios();
      } catch (e) {
        // Si falla la recarga, no afecta la operación exitosa
      }
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
    }
  }
}

