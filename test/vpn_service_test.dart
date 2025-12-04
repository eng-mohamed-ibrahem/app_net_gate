import 'package:app_net_gate/core/services/vpn_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VpnService Platform Channel Test', () {
    const MethodChannel channel = MethodChannel('com.appnetgate/vpn');
    final List<MethodCall> log = <MethodCall>[];

    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
            log.add(methodCall);
            return null;
          });
      log.clear();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('startVpn sends correct method call', () async {
      final service = VpnService();
      await service.startVpn();

      expect(log, hasLength(1));
      expect(log.first.method, 'startVpn');
    });

    test('blockApp sends correct method call with arguments', () async {
      final service = VpnService();
      await service.blockApp('com.example.app');

      expect(log, hasLength(1));
      expect(log.first.method, 'blockApp');
      expect(log.first.arguments, {'packageName': 'com.example.app'});
    });

    test('syncBlockedApps sends correct list', () async {
      final service = VpnService();
      await service.syncBlockedApps(['com.a', 'com.b']);

      expect(log, hasLength(1));
      expect(log.first.method, 'syncBlockedApps');
      expect(log.first.arguments, {
        'packages': ['com.a', 'com.b'],
      });
    });
  });
}
