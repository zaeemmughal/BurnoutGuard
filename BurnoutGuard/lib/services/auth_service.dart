// lib/services/auth_service.dart
import 'api_service.dart';
import 'storage_service.dart';
import '../models/student_model.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _api = ApiService.instance;
  final _storage = StorageService.instance;

  /// Logs in with email/password. Persists token and student info.
  Future<StudentModel> login(String email, String password) async {
    final data = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    });
    final token = data['access_token'] as String? ?? data['token'] as String?;
    if (token == null) throw 'Invalid response from server';
    await _storage.saveToken(token);
    final student = StudentModel.fromJson(
        data['user'] as Map<String, dynamic>? ?? data);
    await _storage.saveStudentInfo(student);
    return student;
  }

  /// Registers a new student. Persists token and student info.
  Future<StudentModel> register(Map<String, dynamic> registrationData) async {
    final data = await _api.post('/auth/register', registrationData);
    final token = data['access_token'] as String? ?? data['token'] as String?;
    if (token == null) throw 'Invalid response from server';
    await _storage.saveToken(token);
    final student = StudentModel.fromJson(
        data['user'] as Map<String, dynamic>? ?? data);
    await _storage.saveStudentInfo(student);
    return student;
  }

  /// Clears all local credentials.
  Future<void> logout() async {
    await _storage.clearAll();
  }

  /// Returns true if a token is currently stored.
  Future<bool> isLoggedIn() async {
    final token = await _storage.getToken();
    return token != null && token.isNotEmpty;
  }

  /// Returns the stored JWT token or null.
  Future<String?> getToken() => _storage.getToken();

  /// Validates the stored token by calling the /auth/me endpoint.
  Future<StudentModel?> validateToken() async {
    try {
      final data = await _api.get('/auth/me');
      final student = StudentModel.fromJson(data);
      await _storage.saveStudentInfo(student);
      return student;
    } catch (_) {
      await _storage.clearAll();
      return null;
    }
  }

  /// Updates profile via PUT /students/{id}.
  Future<StudentModel> updateProfile(
    String id,
    Map<String, dynamic> updates,
  ) async {
    final data = await _api.put('/students/$id', updates);
    final student = StudentModel.fromJson(data);
    await _storage.saveStudentInfo(student);
    return student;
  }
}
