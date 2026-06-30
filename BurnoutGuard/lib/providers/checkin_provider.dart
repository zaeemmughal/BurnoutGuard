// lib/providers/checkin_provider.dart
import 'package:flutter/material.dart';
import '../models/prediction_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class CheckInProvider extends ChangeNotifier {
  bool _isLoading = false;
  int _currentStep = 0;
  PredictionModel? _prediction;
  String? _error;

  // Default values for all 20 questions (must match backend CheckInRequest exactly)
  Map<String, dynamic> _formData = {
    'anxiety_level': 0,
    'self_esteem': 15,
    'mental_health_history': 0,
    'depression': 0,
    'headache': 0,
    'blood_pressure': 1,
    'sleep_quality': 3,
    'breathing_problem': 0,
    'noise_level': 0,
    'living_conditions': 3,
    'safety': 3,
    'basic_needs': 3,
    'academic_performance': 3,
    'study_load': 2,
    'teacher_student_relationship': 3,
    'future_career_concerns': 2,
    'social_support': 3,
    'peer_pressure': 1,
    'extracurricular_activities': 2,
    'bullying': 0,
  };

  bool get isLoading => _isLoading;
  int get currentStep => _currentStep;
  PredictionModel? get prediction => _prediction;
  String? get error => _error;
  Map<String, dynamic> get formData => Map.unmodifiable(_formData);

  final _api = ApiService.instance;

  // ── Form management ────────────────────────────────────────────────────────

  void updateField(String key, dynamic value) {
    _formData[key] = value;
    notifyListeners();
  }

  void nextStep() {
    if (_currentStep < 3) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  void goToStep(int step) {
    _currentStep = step.clamp(0, 3);
    notifyListeners();
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<bool> submitCheckin() async {
    _setLoading(true);
    _error = null;
    try {
      // Coerce every value to int — slider widgets may report doubles,
      // but the backend's Pydantic schema requires strict ints.
      final payload = _formData.map(
        (key, value) => MapEntry(
          key,
          value is double ? value.round() : value,
        ),
      );
      final data = await _api.post('/predict', payload);
      _prediction = PredictionModel.fromJson(data);
      _setLoading(false);
      return true;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return false;
    }
  }

  // ── Reset ──────────────────────────────────────────────────────────────────

  void resetForm() {
    _currentStep = 0;
    _prediction = null;
    _error = null;
    _formData = {
      'anxiety_level': 0,
      'self_esteem': 15,
      'mental_health_history': 0,
      'depression': 0,
      'headache': 0,
      'blood_pressure': 1,
      'sleep_quality': 3,
      'breathing_problem': 0,
      'noise_level': 0,
      'living_conditions': 3,
      'safety': 3,
      'basic_needs': 3,
      'academic_performance': 3,
      'study_load': 2,
      'teacher_student_relationship': 3,
      'future_career_concerns': 2,
      'social_support': 3,
      'peer_pressure': 1,
      'extracurricular_activities': 2,
      'bullying': 0,
    };
    notifyListeners();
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