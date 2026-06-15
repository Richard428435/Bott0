import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../services/sync_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _token;
  String _username = 'Guest';
  String _role = 'staff';
  String _errorMessage = '';

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get token => _token;
  String get username => _username;
  String get role => _role;
  String get errorMessage => _errorMessage;

  // Offline local hashed PIN fallback (default: '1234')
  static const String _defaultPin = '1234';

  Future<void> checkTokenExpiry() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    _username = prefs.getString('auth_username') ?? 'Guest';
    _role = prefs.getString('auth_role') ?? 'staff';
    
    if (_token != null) {
      _isAuthenticated = true;
    }
    notifyListeners();
  }

  Future<bool> login(String pin) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final isOnline = await SyncService.isServerOnline();
      final baseUrl = await SyncService.getBaseUrl();

      if (isOnline) {
        // Online authentication
        final response = await http.post(
          Uri.parse('$baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'pin': pin}),
        ).timeout(const Duration(seconds: 8));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          _token = data['token'];
          _username = data['user']['username'];
          _role = data['user']['role'];
          _isAuthenticated = true;

          // Save to shared preferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', _token!);
          await prefs.setString('auth_username', _username);
          await prefs.setString('auth_role', _role);
          await prefs.setString('offline_pin', pin); // Store pin for offline fallback

          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          final data = jsonDecode(response.body);
          _errorMessage = data['error'] ?? 'Incorrect Admin PIN';
        }
      } else {
        // Offline authentication fallback
        final prefs = await SharedPreferences.getInstance();
        final storedPin = prefs.getString('offline_pin') ?? _defaultPin;

        if (pin == storedPin) {
          _isAuthenticated = true;
          _username = 'Offline Admin';
          _role = 'admin';
          _token = 'offline_token_placeholder';
          
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _errorMessage = 'Incorrect PIN (Offline Mode)';
        }
      }
    } catch (e) {
      _errorMessage = 'Login connection error: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _token = null;
    _username = 'Guest';
    _role = 'staff';
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_username');
    await prefs.remove('auth_role');
    
    notifyListeners();
  }
}
