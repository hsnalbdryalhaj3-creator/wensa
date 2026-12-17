import 'package:flutter/material.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';

/// شاشة مؤقتة: تُستبدل بشاشة التسجيل بعد اعتماد تصميمها. بلا أزرار عمداً.
class AuthPlaceholderScreen extends StatelessWidget {
  const AuthPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          S.of(context).authPlaceholder,
          key: const Key('auth_placeholder'),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
        ),
      ),
    );
  }
}
