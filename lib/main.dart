import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/app_controller.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'data/auth_service.dart';
import 'features/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة الخادم فقط إذا تم تمرير القيم وقت البناء
  if (AppConfig.backendConfigured) {
    try {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        anonKey: AppConfig.supabaseAnonKey,
      );
      AuthService.ready = true;
    } catch (_) {
      AuthService.ready = false;
    }
  }

  final prefs = await SharedPreferences.getInstance();
  runApp(WensaApp(controller: AppController(prefs)));
}

class WensaApp extends StatelessWidget {
  const WensaApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => MaterialApp(
          title: 'ونسة',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          locale: controller.locale, // RTL/LTR تلقائياً حسب اللغة
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
