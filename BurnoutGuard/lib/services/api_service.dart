// lib/services/api_service.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import 'storage_service.dart';

/// Navigated to login when a 401 is received anywhere in the app.
/// Set this from main.dart after the navigator key is created.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  late final Dio _dio;

  void init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout:
            Duration(seconds: AppConfig.connectTimeoutSeconds),
        receiveTimeout:
            Duration(seconds: AppConfig.receiveTimeoutSeconds),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Auth token interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await StorageService.instance.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            // Token expired — clear storage and redirect to login
            await StorageService.instance.clearAll();
            navigatorKey.currentState
                ?.pushNamedAndRemoveUntil('/login', (_) => false);
          }
          return handler.next(error);
        },
      ),
    );
  }

  // ── HTTP helpers ──────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      return response.data ?? {};
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParams,
      );
      return response.data ?? {};
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<dynamic> getList(
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    try {
      final response = await _dio.get(path, queryParameters: queryParams);
      return response.data;
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _dio.put<Map<String, dynamic>>(path, data: body);
      return response.data ?? {};
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  Future<void> delete(String path) async {
    try {
      await _dio.delete(path);
    } on DioException catch (e) {
      throw _parseError(e);
    }
  }

  // ── Error parser ──────────────────────────────────────────────────────────
  String _parseError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data['detail'] != null) {
        return data['detail'].toString();
      }
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      return 'Server error (${e.response!.statusCode})';
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet.';
      case DioExceptionType.connectionError:
        return 'Cannot connect to server. Please try again.';
      default:
        return e.message ?? 'An unexpected error occurred.';
    }
  }
}
