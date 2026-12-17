import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const WensaApp());
}

class WensaApp extends StatelessWidget {
  const WensaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ونسة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      locale: const Locale('ar'), // RTL تلقائياً؛ شاشة اختيار اللغة لاحقاً
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _FoundationScreen(),
    );
  }
}

/// شاشة مؤقتة للتأكد من سلامة البناء والهوية فقط. ليست شاشة نهائية.
class _FoundationScreen extends StatelessWidget {
  const _FoundationScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('ونسة',
                key: Key('app_title'),
                style: TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.bold,
                    color: AppColors.gold)),
            SizedBox(height: 12),
            Text('WENSA',
                style: TextStyle(
                    letterSpacing: 6, color: AppColors.textSecondary)),
            SizedBox(height: 32),
            Text('نسخة الأساس - قيد التطوير',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
