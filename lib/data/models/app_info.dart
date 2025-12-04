import 'dart:typed_data';

class AppInfo {
  final String name;
  final String packageName;
  final Uint8List icon;
  bool isBlocked;

  AppInfo({
    required this.name,
    required this.packageName,
    required this.icon,
    this.isBlocked = false,
  });
}
