import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  UserModel? _currentUser;
  final String _adminUsername = "admin_solapur";
  final String _adminPassword = "secure_admin_123";

  AuthService() {
    _loadUser();
  }

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('current_user');
    if (userStr != null) {
      _currentUser = UserModel.fromJson(jsonDecode(userStr));
      notifyListeners();
    }
  }

  Future<bool> login(String usernameOrPhone, String password, {bool asAdmin = false}) async {
    final cleanUsername = usernameOrPhone.trim();
    final cleanPassword = password.trim();

    // Admin Security: Check against hardcoded credentials
    if (asAdmin) {
      if (cleanUsername == _adminUsername && cleanPassword == _adminPassword) {
        _currentUser = UserModel(
          id: 'SOL-MUNI-ADMIN-01',
          name: 'Admin Solapur',
          username: _adminUsername,
          phone: '+91-000-000-0000',
          role: UserRole.admin,
        );
        await _saveUser();
        notifyListeners();
        return true;
      }
      return false;
    }

    // Citizen Login: Check against stored users
    final prefs = await SharedPreferences.getInstance();
    final usersList = prefs.getStringList('registered_citizens') ?? [];
    
    for (var userJson in usersList) {
      final data = jsonDecode(userJson);
      if ((data['username'] == cleanUsername || data['phone'] == cleanUsername) && data['password'] == cleanPassword) {
        _currentUser = UserModel.fromJson(data);
        await _saveUser();
        notifyListeners();
        return true;
      }
    }
    
    return false;
  }

  Future<bool> register(String name, String username, String phone, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersList = prefs.getStringList('registered_citizens') ?? [];
    
    // Check if exists
    for (var userJson in usersList) {
      final data = jsonDecode(userJson);
      if (data['username'] == username || data['phone'] == phone) return false;
    }

    final newUser = UserModel(
      id: 'USR${DateTime.now().millisecondsSinceEpoch % 10000}',
      name: name,
      username: username,
      phone: phone,
      role: UserRole.citizen,
    );

    final userData = newUser.toJson();
    userData['password'] = password; // Store password for simple mock auth

    usersList.add(jsonEncode(userData));
    await prefs.setStringList('registered_citizens', usersList);
    
    return true;
  }

  Future<void> _saveUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (_currentUser != null) {
      await prefs.setString('current_user', jsonEncode(_currentUser!.toJson()));
    } else {
      await prefs.remove('current_user');
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _saveUser();
    notifyListeners();
  }
}
