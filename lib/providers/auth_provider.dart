import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  UserModel? _user;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.login(username, password);

      if (result['success'] == true) {
        final data = result['data'];
        if (data is Map<String, dynamic> &&
            data['token'] != null &&
            data['user'] is Map<String, dynamic>) {
          await _api.setToken(data['token'].toString());
          _user = UserModel.fromJson(data['user']);
          _isLoggedIn = true;
          _isLoading = false;
          notifyListeners();
          return true;
        }
        _error = 'Réponse serveur invalide.';
        _isLoading = false;
        notifyListeners();
        return false;
      } else {
        _error = result['message']?.toString() ??
            'Identifiant ou mot de passe incorrect.';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.register(
        name: name,
        username: username,
        email: email,
        password: password,
      );

      if (result['success'] == true) {
        final data = result['data'];
        if (data is Map<String, dynamic> &&
            data['token'] != null &&
            data['user'] is Map<String, dynamic>) {
          await _api.setToken(data['token'].toString());
          _user = UserModel.fromJson(data['user']);
          _isLoggedIn = true;
          _isLoading = false;
          notifyListeners();
          return true;
        }
        _error = 'Réponse serveur invalide.';
        _isLoading = false;
        notifyListeners();
        return false;
      } else {
        _error =
            result['message']?.toString() ?? 'Erreur lors de l\'inscription';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {}

    _user = null;
    _isLoggedIn = false;
    await _api.clearToken();
    notifyListeners();
  }

  Future<void> checkAuth() async {
    final token = await _api.token;
    if (token != null) {
      try {
        final result = await _api.getMe();
        if (result['success'] == true && result['data'] != null) {
          _user = UserModel.fromJson(result['data']['user']);
          _isLoggedIn = true;
        } else {
          await _api.clearToken();
        }
      } catch (_) {
        await _api.clearToken();
      }
    }
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

