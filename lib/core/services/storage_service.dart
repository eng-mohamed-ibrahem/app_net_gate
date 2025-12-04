import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _blockedAppsKey = 'blocked_apps';

  Future<List<String>> getBlockedApps() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_blockedAppsKey) ?? [];
  }

  Future<void> saveBlockedApps(List<String> blockedApps) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_blockedAppsKey, blockedApps);
  }

  Future<void> addBlockedApp(String packageName) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> current = prefs.getStringList(_blockedAppsKey) ?? [];
    if (!current.contains(packageName)) {
      current.add(packageName);
      await prefs.setStringList(_blockedAppsKey, current);
    }
  }

  Future<void> removeBlockedApp(String packageName) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> current = prefs.getStringList(_blockedAppsKey) ?? [];
    if (current.contains(packageName)) {
      current.remove(packageName);
      await prefs.setStringList(_blockedAppsKey, current);
    }
  }
}
