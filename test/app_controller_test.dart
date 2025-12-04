import 'dart:typed_data';

import 'package:app_net_gate/data/models/app_info.dart';
import 'package:app_net_gate/data/repositories/app_repository.dart';
import 'package:app_net_gate/features/apps/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';

// Manual Mock
class MockAppRepository implements AppRepository {
  List<AppInfo> mockApps = [
    AppInfo(
      name: 'App 1',
      packageName: 'com.app1',
      icon: Uint8List(0),
      isBlocked: false,
    ),
    AppInfo(
      name: 'App 2',
      packageName: 'com.app2',
      icon: Uint8List(0),
      isBlocked: true,
    ),
  ];

  @override
  Future<List<AppInfo>> getInstalledApps() async {
    return mockApps;
  }

  @override
  Future<bool> toggleAppBlock(AppInfo app) async {
    app.isBlocked = !app.isBlocked;
    return true;
  }

  @override
  Future<bool> blockAll(List<AppInfo> apps) async {
    for (var app in apps) {
      app.isBlocked = true;
    }
    return true;
  }

  @override
  Future<void> unblockAll(List<AppInfo> apps) async {
    for (var app in apps) {
      app.isBlocked = false;
    }
  }

  @override
  Future<void> syncVpnState() async {}
}

void main() {
  group('AppController Tests', () {
    late AppController controller;
    late MockAppRepository mockRepo;

    setUp(() {
      mockRepo = MockAppRepository();
      controller = AppController(mockRepo);
    });

    test('Initial load should populate apps', () async {
      // Wait for the initial load triggered in constructor
      await Future.delayed(Duration.zero);

      expect(controller.apps.length, 2);
      expect(controller.totalApps, 2);
      expect(controller.blockedAppsCount, 1);
      expect(controller.allowedAppsCount, 1);
    });

    test('Toggle app should update state', () async {
      await Future.delayed(Duration.zero);
      final app = controller.apps[0]; // App 1, not blocked

      await controller.toggleApp(app);

      expect(app.isBlocked, true);
      // Note: In a real app, notifyListeners would trigger UI rebuild.
      // Here we check the object state.
    });

    test('Block all should block all apps', () async {
      await Future.delayed(Duration.zero);

      await controller.blockAll();

      expect(controller.blockedAppsCount, 2);
      expect(controller.allowedAppsCount, 0);
    });

    test('Unblock all should unblock all apps', () async {
      await Future.delayed(Duration.zero);
      await controller.blockAll(); // Ensure all blocked first

      await controller.unblockAll();

      expect(controller.blockedAppsCount, 0);
      expect(controller.allowedAppsCount, 2);
    });
  });
}
