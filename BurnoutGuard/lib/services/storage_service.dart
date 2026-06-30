// lib/services/storage_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_model.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  // ── Keys ──────────────────────────────────────────────────────────────────
  static const _keyToken = 'jwt_token';
  static const _keyStudentId = 'student_id';
  static const _keyStudentName = 'student_name';
  static const _keyStudentEmail = 'student_email';
  static const _keyStudentUniversity = 'student_university';
  static const _keyStudentSemester = 'student_semester';
  static const _keyStudentMajor = 'student_major';

  // ── Token (secure) ────────────────────────────────────────────────────────
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _keyToken, value: token);
  }

  Future<String?> getToken() async {
    return _secureStorage.read(key: _keyToken);
  }

  Future<void> clearToken() async {
    await _secureStorage.delete(key: _keyToken);
  }

  // ── Student info (shared prefs, non-sensitive) ────────────────────────────
  Future<void> saveStudentInfo(StudentModel student) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyStudentId, student.id);
    await prefs.setString(_keyStudentName, student.name);
    await prefs.setString(_keyStudentEmail, student.email);
    if (student.university != null) {
      await prefs.setString(_keyStudentUniversity, student.university!);
    }
    if (student.semester != null) {
      await prefs.setInt(_keyStudentSemester, student.semester!);
    }
    if (student.major != null) {
      await prefs.setString(_keyStudentMajor, student.major!);
    }
  }

  Future<StudentModel?> getStudentInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_keyStudentId);
    if (id == null) return null;
    return StudentModel(
      id: id,
      name: prefs.getString(_keyStudentName) ?? '',
      email: prefs.getString(_keyStudentEmail) ?? '',
      university: prefs.getString(_keyStudentUniversity),
      semester: prefs.getInt(_keyStudentSemester),
      major: prefs.getString(_keyStudentMajor),
    );
  }

  Future<void> clearStudentInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyStudentId);
    await prefs.remove(_keyStudentName);
    await prefs.remove(_keyStudentEmail);
    await prefs.remove(_keyStudentUniversity);
    await prefs.remove(_keyStudentSemester);
    await prefs.remove(_keyStudentMajor);
  }

  Future<void> clearAll() async {
    await clearToken();
    await clearStudentInfo();
  }
}
