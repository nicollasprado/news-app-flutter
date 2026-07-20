import 'dart:io';

import 'package:app/app/routes.dart';
import 'package:app/core/favorites_store.dart';
import 'package:app/modules/auth/login_screen.dart';
import 'package:app/modules/settings/settings_screen.dart';
import 'package:app/modules/shell/main_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await favoritesStore.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyNews',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.main,
      routes: {
        AppRoutes.main: (_) => const MainScaffold(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.settings: (_) => const SettingsScreen(),
      },
    );
  }
}
