import 'package:flutter/material.dart';
import '../../core/fade_route.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/auth_service.dart';
import '../auth/auth_screen.dart';

/// شاشة مؤقتة بعد نجاح الدخول: تُستبدل بشاشة إنشاء الملف الشخصي.
/// زر الخروج حقيقي ويعمل.
class ProfilePlaceholderScreen extends StatelessWidget {
  const ProfilePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final email = AuthService.email ?? '';
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.profilePlaceholder,
                key: const Key('profile_placeholder'),
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                s.signedInAs(email),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () async {
                  final nav = Navigator.of(context);
                  await AuthService.signOut();
                  nav.pushReplacement(fadeRoute(const AuthScreen()));
                },
                child: Text(s.signOut,
                    style: const TextStyle(color: AppColors.gold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
