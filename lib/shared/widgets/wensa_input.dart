import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

InputDecoration wensaInputDecoration(String hint, {Widget? suffix}) {
  OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c, width: 1.5),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF6E6F85)),
    filled: true,
    fillColor: AppColors.card,
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: border(Colors.transparent),
    enabledBorder: border(Colors.transparent),
    focusedBorder: border(AppColors.primary),
    errorBorder: border(AppColors.error),
    focusedErrorBorder: border(AppColors.error),
    errorStyle: const TextStyle(color: AppColors.error),
  );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 14, color: AppColors.textSecondary)),
      );
}

/// دائرة أيقونة علوية بحد ذهبي (تُستخدم في شاشات الاستعادة).
class HeroIcon extends StatelessWidget {
  const HeroIcon(this.icon, {super.key});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 84,
        height: 84,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.card,
          border: Border.all(color: const Color(0x99C9A34A), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x667139D8), blurRadius: 36),
          ],
        ),
        child: Icon(icon, size: 38, color: AppColors.gold),
      );
}
