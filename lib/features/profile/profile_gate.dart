import 'package:flutter/material.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/profile_service.dart';
import 'me_screen.dart';
import 'profile_setup_screen.dart';

/// بوابة بعد تسجيل الدخول: إن لم يكن للمستخدم ملف شخصي يُنشئه، وإلا يدخل.
class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key});

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  late Future<Profile?> _future = ProfileService.myProfile();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return FutureBuilder<Profile?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
                child: CircularProgressIndicator(color: AppColors.gold)),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.gateError,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 15)),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(
                          () => _future = ProfileService.myProfile()),
                      child: Text(s.retry,
                          style: const TextStyle(color: AppColors.gold)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final profile = snap.data;
        return profile == null
            ? const ProfileSetupScreen()
            : MeScreen(profile: profile);
      },
    );
  }
}
