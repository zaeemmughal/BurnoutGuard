// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isAuthenticated = false;
  StudentModel? _student;
  String? _error;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  StudentModel? get student => _student;
  String? get error => _error;

  final _auth = AuthService.instance;
  final _storage = StorageService.instance;

  // ── Auth checks ───────────────────────────────────────────────────────────

  Future<bool> checkAuthStatus() async {
    _setLoading(true);
    final loggedIn = await _auth.isLoggedIn();
    if (!loggedIn) {
      _isAuthenticated = false;
      _student = null;
      _setLoading(false);
      return false;
    }
    final student = await _auth.validateToken();
    _isAuthenticated = student != null;
    _student = student;
    if (!_isAuthenticated) {
      // Token invalid — try loading cached info
      _student = await _storage.getStudentInfo();
    }
    _setLoading(false);
    return _isAuthenticated;
  }

  // ── Login ─────────────────────────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    try {
      _student = await _auth.login(email, password);
      _isAuthenticated = true;
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ── Register ──────────────────────────────────────────────────────────────

  Future<bool> register(Map<String, dynamic> data) async {
    _setLoading(true);
    _error = null;
    try {
      _student = await _auth.register(data);
      _isAuthenticated = true;
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await _auth.logout();
    _student = null;
    _isAuthenticated = false;
    _error = null;
    notifyListeners();
  }

  // ── Profile update ────────────────────────────────────────────────────────

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    if (_student == null) return false;
    _setLoading(true);
    _error = null;
    try {
      _student = await _auth.updateProfile(_student!.id, data);
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
