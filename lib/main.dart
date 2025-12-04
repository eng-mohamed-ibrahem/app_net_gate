import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/services/storage_service.dart';
import 'core/services/vpn_service.dart';
import 'data/repositories/app_repository.dart';
import 'features/apps/app_controller.dart';
import 'features/dashboard/home_screen.dart';
import 'localization/app_localizations.dart';
import 'localization/locale_provider.dart';

void main() {
  runApp(const AppNetGateApp());
}

class AppNetGateApp extends StatelessWidget {
  const AppNetGateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => StorageService()),
        Provider(create: (_) => VpnService()),
        ProxyProvider2<StorageService, VpnService, AppRepository>(
          update: (_, storage, vpn, previous) => AppRepository(storage, vpn),
        ),
        ChangeNotifierProxyProvider<AppRepository, AppController>(
          create: (context) => AppController(context.read<AppRepository>()),
          update: (_, repo, previous) => previous ?? AppController(repo),
        ),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MaterialApp(
            title: 'AppNetGate',
            locale: localeProvider.locale,
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.dark,
              ),
            ),
            themeMode: ThemeMode.system,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
