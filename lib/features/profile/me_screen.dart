import 'package:flutter/material.dart';
import '../../core/fade_route.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/auth_service.dart';
import '../../data/profile_service.dart';
import '../../shared/widgets/user_avatar.dart';
import '../../shared/widgets/verified_badge.dart';
import '../auth/auth_screen.dart';

/// شاشة مؤقتة تعرض ملفك الشخصي. تُستبدل بالصفحة الرئيسية للمحادثات لاحقاً.
class MeScreen extends StatelessWidget {
  const MeScreen({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                UserAvatar(
                    name: profile.displayName, url: profile.avatarUrl, size: 104),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(profile.displayName,
                          key: const Key('me_name'),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w800)),
                    ),
                    if (profile.isVerified) ...[
                      const SizedBox(width: 8),
                      const VerifiedBadge(size: 22),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text('@${profile.username}',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                        fontSize: 16, color: AppColors.gold)),
                if (profile.phone != null) ...[
                  const SizedBox(height: 4),
                  Text(profile.phone!,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                          fontSize: 14, color: AppColors.textSecondary)),
                ],
                const SizedBox(height: 32),
                Text(s.homePending,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    await AuthService.signOut();
                    nav.pushAndRemoveUntil(
                        fadeRoute(const AuthScreen()), (route) => false);
                  },
                  child: Text(s.signOut,
                      style: const TextStyle(color: AppColors.gold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
