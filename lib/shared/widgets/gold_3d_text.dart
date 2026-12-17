import 'package:flutter/material.dart';

/// نص ذهبي فخم بتأثير شبه ثلاثي الأبعاد:
/// طبقة خلفية ببروز (سماكة) وظل، وفوقها وجه متدرج لامع.
class Gold3DText extends StatelessWidget {
  const Gold3DText(this.text, {super.key, this.fontSize = 72});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      height: 1.3,
    );

    return Stack(
      alignment: Alignment.center,
      children: [
        // الطبقة الخلفية: السماكة والظل
        Text(
          text,
          style: base.copyWith(
            color: const Color(0xFF9C7A2E),
            shadows: const [
              Shadow(offset: Offset(1, 1), color: Color(0xFF8A6A22)),
              Shadow(offset: Offset(2, 2), color: Color(0xFF7D5F1E)),
              Shadow(offset: Offset(3, 3), color: Color(0xFF6F531A)),
              Shadow(offset: Offset(4, 4), color: Color(0xFF624816)),
              Shadow(offset: Offset(5, 5), color: Color(0xFF553D12)),
              Shadow(
                  offset: Offset(8, 12),
                  blurRadius: 16,
                  color: Color(0xA6000000)),
            ],
          ),
        ),
        // الوجه الأمامي: تدرج ذهبي لامع
        ExcludeSemantics(
          child: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFBEFB8),
                Color(0xFFE9C96E),
                Color(0xFFC9A34A),
                Color(0xFFA8802C),
                Color(0xFFE2C06A),
              ],
              stops: [0.0, 0.30, 0.52, 0.72, 1.0],
            ).createShader(bounds),
            child: Text(text, style: base.copyWith(color: Colors.white)),
          ),
        ),
      ],
    );
  }
}
