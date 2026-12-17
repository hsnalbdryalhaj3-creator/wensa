import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/gold_3d_text.dart';
import '../../shared/widgets/wensa_logo.dart';
import '../../core/app_controller.dart';
import '../../core/fade_route.dart';
import '../../core/l10n/strings.dart';
import '../../data/auth_service.dart';
import '../auth/auth_screen.dart';
import '../onboarding/profile_placeholder_screen.dart';
import '../onboarding/language_screen.dart';

/// شاشة البداية (Splash) - تصميم معتمد.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _timer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // احترام إعداد "تقليل الحركة" في النظام
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _c.value = 1;
    } else {
      _c.forward();
    }
    _timer = Timer(Duration(milliseconds: reduce ? 1200 : 2800), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final chosen = AppScope.of(context).hasChosenLanguage;
    final Widget page;
    if (!chosen) {
      page = const LanguageScreen();
    } else if (AuthService.isSignedIn) {
      page = const ProfilePlaceholderScreen();
    } else {
      page = const AuthScreen();
    }
    Navigator.of(context).pushReplacement(fadeRoute(page));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  Widget _rise(Animation<double> a, Widget child) {
    return AnimatedBuilder(
      animation: a,
      child: child,
      builder: (_, child) => Opacity(
        opacity: a.value,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - a.value)),
          child: Transform.scale(scale: 0.96 + 0.04 * a.value, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mark = CurvedAnimation(
        parent: _c, curve: const Interval(0.0, 0.4, curve: Curves.easeOut));
    final name = CurvedAnimation(
        parent: _c, curve: const Interval(0.1, 0.5, curve: Curves.easeOut));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // التوهج البنفسجي
          Align(
            alignment: const Alignment(0, -0.35),
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => Opacity(
                opacity: 0.55 + 0.45 * _c.value,
                child: Container(
                  width: 420,
                  height: 420,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Color(0x617139D8), Color(0x007139D8)],
                      stops: [0.0, 0.68],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // المحتوى
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _rise(mark, const WensaLogo()),
                const SizedBox(height: 26),
                _rise(name, const Gold3DText('ونسة')),
                const SizedBox(height: 6),
                _rise(
                  name,
                  const Text(
                    'WENSA',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 8,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _rise(
                  name,
                  Text(
                    S.of(context).splashTagline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 16, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          // شريط التحميل
          Positioned(
            left: 0,
            right: 0,
            bottom: 96,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Container(
                  width: 120,
                  height: 3,
                  color: AppColors.card,
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (_, __) => FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 0.08 + 0.92 * _c.value,
                      child: const ColoredBox(color: AppColors.primary),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 44,
            child: Text(
              S.of(context).version,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
