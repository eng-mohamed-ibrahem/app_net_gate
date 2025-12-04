import 'package:flutter/material.dart';

import '../../data/models/app_info.dart';
import '../../data/repositories/app_repository.dart';

class AppController extends ChangeNotifier {
  final AppRepository _repository;

  List<AppInfo> _apps = [];
  bool _isLoading = true;
  String? _error;
  String _searchQuery = '';

  AppController(this._repository) {
    _loadApps();
  }

  List<AppInfo> get apps => _apps;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  int get totalApps => _apps.length;
  int get blockedAppsCount => _apps.where((a) => a.isBlocked).length;
  int get allowedAppsCount => totalApps - blockedAppsCount;

  List<AppInfo> get filteredApps {
    if (_searchQuery.isEmpty) return _apps;
    final q = _searchQuery.toLowerCase();
    return _apps
        .where(
          (a) =>
              a.name.toLowerCase().contains(q) ||
              a.packageName.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> _loadApps() async {
    try {
      _isLoading = true;
      notifyListeners();
      _apps = await _repository.getInstalledApps();
      await _repository.syncVpnState();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> toggleApp(AppInfo app) async {
    final success = await _repository.toggleAppBlock(app);
    notifyListeners();
    return success;
  }

  Future<bool> blockAll() async {
    final success = await _repository.blockAll(_apps);
    notifyListeners();
    return success;
  }

  Future<void> unblockAll() async {
    await _repository.unblockAll(_apps);
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}
