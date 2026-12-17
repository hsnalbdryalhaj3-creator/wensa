import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// شاشة مؤقتة: تُستبدل بشاشة اختيار اللغة بعد اعتماد تصميمها.
/// لا تحتوي أزراراً عمداً.
class LanguagePlaceholderScreen extends StatelessWidget {
  const LanguagePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'شاشة اختيار اللغة - قيد التصميم',
          key: Key('language_placeholder'),
          style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
        ),
      ),
    );
  }
}
