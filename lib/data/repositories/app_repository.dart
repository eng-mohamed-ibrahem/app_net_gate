import 'package:installed_apps/app_info.dart' as ia;
import 'package:installed_apps/installed_apps.dart';

import '../../core/services/storage_service.dart';
import '../../core/services/vpn_service.dart';
import '../models/app_info.dart';

class AppRepository {
  final StorageService _storageService;
  final VpnService _vpnService;

  AppRepository(this._storageService, this._vpnService);

  Future<List<AppInfo>> getInstalledApps() async {
    // Get blocked list first
    final blockedPackages = await _storageService.getBlockedApps();

    // Get installed apps (including system apps)
    List<ia.AppInfo> apps = await InstalledApps.getInstalledApps(
      withIcon: true,
      packageNamePrefix: '',
      excludeSystemApps:
          false, // Include system apps like YouTube, Chrome, etc.
    );

    // Map to AppInfo
    List<AppInfo> appInfos = [];
    for (var app in apps) {
      if (app.icon != null) {
        appInfos.add(
          AppInfo(
            name: app.name,
            packageName: app.packageName,
            icon: app.icon!,
            isBlocked: blockedPackages.contains(app.packageName),
          ),
        );
      }
    }

    // Sort: Blocked first, then alphabetical
    appInfos.sort((a, b) {
      if (a.isBlocked != b.isBlocked) {
        return a.isBlocked ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return appInfos;
  }

  Future<bool> toggleAppBlock(AppInfo app) async {
    app.isBlocked = !app.isBlocked;
    if (app.isBlocked) {
      // Request VPN permission before blocking
      final hasPermission = await _ensureVpnPermission();
      if (!hasPermission) {
        // Revert the change if permission denied
        app.isBlocked = false;
        return false;
      }
      await _storageService.addBlockedApp(app.packageName);
      await _vpnService.blockApp(app.packageName);
    } else {
      await _storageService.removeBlockedApp(app.packageName);
      await _vpnService.unblockApp(app.packageName);
    }
    return true;
  }

  Future<bool> blockAll(List<AppInfo> apps) async {
    // Request VPN permission before blocking
    final hasPermission = await _ensureVpnPermission();
    if (!hasPermission) {
      return false;
    }

    List<String> packages = [];
    for (var app in apps) {
      app.isBlocked = true;
      packages.add(app.packageName);
    }
    await _storageService.saveBlockedApps(packages);
    await _vpnService.syncBlockedApps(packages);
    return true;
  }

  Future<void> unblockAll(List<AppInfo> apps) async {
    for (var app in apps) {
      app.isBlocked = false;
    }
    await _storageService.saveBlockedApps([]);
    await _vpnService.syncBlockedApps([]);
  }

  Future<void> syncVpnState() async {
    final blockedPackages = await _storageService.getBlockedApps();
    if (blockedPackages.isNotEmpty) {
      // Check if VPN is prepared
      final isPrepared = await _vpnService.isVpnPrepared();
      if (isPrepared) {
        // Ensure VPN is started/synced on app launch if there are blocked apps
        await _vpnService.startVpn();
        await _vpnService.syncBlockedApps(blockedPackages);
      }
      // If not prepared, we'll request permission when user tries to block an app
    }
  }

  /// Ensures VPN permission is granted
  /// Returns true if permission is granted, false otherwise
  Future<bool> _ensureVpnPermission() async {
    final isPrepared = await _vpnService.isVpnPrepared();
    if (isPrepared) {
      return true;
    }
    // Request permission
    return await _vpnService.requestVpnPermission();
  }
}
