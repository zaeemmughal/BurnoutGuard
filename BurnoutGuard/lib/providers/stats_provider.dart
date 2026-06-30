// lib/providers/stats_provider.dart
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/checkin_model.dart';
import '../services/api_service.dart';

class StatsProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isLoadingMore = false;
  List<CheckInModel> _checkins = [];
  Map<String, dynamic> _stats = {};
  String? _error;
  int _page = 1;
  bool _hasMore = true;
  String? _activeFilter; // null = all, 'Low', 'Moderate', 'High'

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  List<CheckInModel> get checkins => _checkins;
  Map<String, dynamic> get stats => _stats;
  String? get error => _error;
  bool get hasMore => _hasMore;
  String? get activeFilter => _activeFilter;

  final _api = ApiService.instance;

  /// Filtered view based on _activeFilter.
  List<CheckInModel> get filteredCheckins {
    if (_activeFilter == null) return _checkins;
    return _checkins
        .where((c) =>
            c.predictedStressLevel.toLowerCase() ==
            _activeFilter!.toLowerCase())
        .toList();
  }

  // ── Load history ───────────────────────────────────────────────────────────

  Future<void> loadHistory({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
      _checkins = [];
    }
    _setLoading(true);
    _error = null;
    try {
      final data = await _api.getList('/checkins', queryParams: {
        'skip': (_page - 1) * AppConfig.pageSize,
        'limit': AppConfig.pageSize,
      });
      final items = (data as List<dynamic>)
          .map((e) => CheckInModel.fromJson(e as Map<String, dynamic>))
          .toList();
      if (refresh) {
        _checkins = items;
      } else {
        _checkins.addAll(items);
      }
      _hasMore = items.length >= AppConfig.pageSize;
      _page++;
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final data = await _api.getList('/checkins', queryParams: {
        'skip': (_page - 1) * AppConfig.pageSize,
        'limit': AppConfig.pageSize,
      });
      final items = (data as List<dynamic>)
          .map((e) => CheckInModel.fromJson(e as Map<String, dynamic>))
          .toList();
      _checkins.addAll(items);
      _hasMore = items.length >= AppConfig.pageSize;
      _page++;
    } catch (_) {}
    _isLoadingMore = false;
    notifyListeners();
  }

  // ── Load stats ─────────────────────────────────────────────────────────────

  Future<void> loadStats() async {
    _setLoading(true);
    _error = null;
    try {
      _stats = await _api.get('/students/stats');
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<void> refresh() => loadHistory(refresh: true);

  void setFilter(String? level) {
    _activeFilter = level;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ── Derived stats (computed locally) ──────────────────────────────────────

  double get averageScore {
    if (_checkins.isEmpty) return 0;
    return _checkins.map((c) => c.stressScore).reduce((a, b) => a + b) /
        _checkins.length;
  }

  String get mostCommonLevel {
    if (_checkins.isEmpty) return '—';
    final counts = <String, int>{};
    for (final c in _checkins) {
      counts[c.predictedStressLevel] =
          (counts[c.predictedStressLevel] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  Map<String, int> get levelDistribution {
    final counts = {'Low': 0, 'Moderate': 0, 'High': 0};
    for (final c in _checkins) {
      counts[c.predictedStressLevel] =
          (counts[c.predictedStressLevel] ?? 0) + 1;
    }
    return counts;
  }

  /// Last 7 unique days of check-ins for the line chart.
  List<CheckInModel> get last7Days {
    final now = DateTime.now();
    final cutoff = now.subtract(const Duration(days: 7));
    return _checkins
        .where((c) => c.checkedInAt.isAfter(cutoff))
        .toList()
        .reversed
        .toList();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}