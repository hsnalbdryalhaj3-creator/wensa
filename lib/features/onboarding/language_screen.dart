import 'package:flutter/material.dart';
import '../../core/app_controller.dart';
import '../../core/fade_route.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/wensa_logo.dart';
import '../auth/auth_screen.dart';

/// شاشة اختيار اللغة - تصميم معتمد.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final isAr = app.locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Align(
            alignment: const Alignment(0, -1.25),
            child: Container(
              width: 420,
              height: 420,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x4D7139D8), Color(0x007139D8)],
                  stops: [0.0, 0.68],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 48),
                  const WensaLogo(size: 72),
                  const SizedBox(height: 28),
                  Text(
                    s.chooseLanguage,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.chooseLanguageSub,
                    style: const TextStyle(
                      fontSize: 16,
                      letterSpacing: 1,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 48),
                  _LanguageCard(
                    badge: 'ع',
                    title: 'العربية',
                    subtitle: 'Arabic',
                    selected: isAr,
                    onTap: () => app.previewLocale(const Locale('ar')),
                  ),
                  const SizedBox(height: 16),
                  _LanguageCard(
                    badge: 'En',
                    title: 'English',
                    subtitle: 'الإنجليزية',
                    selected: !isAr,
                    onTap: () => app.previewLocale(const Locale('en')),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    s.languageHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13,
                        height: 1.7,
                        color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: () async {
                        final nav = Navigator.of(context);
                        await app.confirmLanguage();
                        nav.pushReplacement(
                            fadeRoute(const AuthScreen()));
                      },
                      child: Text(
                        s.next,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$title $subtitle',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 88,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 2,
            ),
            boxShadow: selected
                ? const [BoxShadow(color: Color(0x597139D8), blurRadius: 28)]
                : const [],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? const Color(0x80C9A34A)
                        : const Color(0x599A9BB0),
                  ),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color:
                        selected ? AppColors.gold : AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              selected
                  ? Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: AppColors.gold),
                      child: const Icon(Icons.check,
                          size: 16, color: AppColors.background),
                    )
                  : Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFF4A4B60), width: 2),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
