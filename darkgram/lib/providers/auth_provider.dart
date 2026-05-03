import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/api_service.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;
  late Future<void> _initializationFuture;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;
  Future<void> get initializationFuture => _initializationFuture;

  AuthProvider() {
    _initializationFuture = _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    final userData = prefs.getString(AppConstants.userKey);

    if (token != null && userData != null) {
      _token = token;
      _user = User.fromJson(jsonDecode(userData));
      refreshProfile(); // Get fresh stats
    }
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    if (_token == null) return;
    try {
      final response = await ApiService.getProfile(_token!);
      if (response.statusCode == 200) {
        debugPrint('Profile Refreshed: ${response.body}');
        _user = User.fromJson(jsonDecode(response.body));
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error refreshing profile: $e');
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.login(email, password);
      debugPrint('Login Response Code: ${response.statusCode}');
      debugPrint('Login Response Body: ${response.body}');
      
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        _token = data['token'];
        _user = User.fromJson(data['user']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, _token!);
        await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));

        _isLoading = false;
        notifyListeners();
        return null; // success
      } else {
        debugPrint('Login Failed Server Message: ${data['msg']}');
        _isLoading = false;
        notifyListeners();
        return data['msg'] ?? 'Login failed with status ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('Login Exception: $e');
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<bool> signup(
    String email,
    String password,
    String username, {
    String? bio,
    List<int>? imageBytes,
    String? filename,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.signup(
        email,
        password,
        username,
        bio: bio,
        imageBytes: imageBytes,
        filename: filename,
      );

      if (response.statusCode == 201) {
        final content = await response.stream.bytesToString();
        final data = jsonDecode(content);
        
        _token = data['token'];
        _user = User.fromJson(data['user']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, _token!);
        await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
    notifyListeners();
  }
}
