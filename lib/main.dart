import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/menu_provider.dart';
import 'providers/scan_provider.dart';
import 'screens/auth_gate.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/local_storage_service.dart';
import 'services/ocr_service.dart';
import 'services/openai_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseAnonKey,
  );
  final localStorage = LocalStorageService();
  await localStorage.initialize();

  runApp(MenuOptimizerApp(localStorage: localStorage));
}

class MenuOptimizerApp extends StatelessWidget {
  const MenuOptimizerApp({required this.localStorage, super.key});

  final LocalStorageService localStorage;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: localStorage),
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => DatabaseService()),
        Provider(create: (_) => OcrService()),
        Provider(create: (_) => OpenAiService()),
        ChangeNotifierProvider(
          create: (context) => AuthProvider(context.read<AuthService>()),
        ),
        ChangeNotifierProvider(
          create: (context) => MenuProvider(
            context.read<DatabaseService>(),
            context.read<LocalStorageService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => ScanProvider(
            context.read<OcrService>(),
            context.read<OpenAiService>(),
            context.read<LocalStorageService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Menu Optimizer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const AuthGate(),
      ),
    );
  }
}
