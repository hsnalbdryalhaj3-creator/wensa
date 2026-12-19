import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// شارة التوثيق الذهبية ✅
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'حساب موثّق',
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF7E4A1), Color(0xFFC9A34A), Color(0xFF8F6B20)],
          ),
        ),
        child: Icon(Icons.check, size: size * 0.66, color: AppColors.background),
      ),
    );
  }
}
