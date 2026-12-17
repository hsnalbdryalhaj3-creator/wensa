import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wensa/main.dart';

void main() {
  testWidgets('شاشة البداية تعرض ونسة ثم تنتقل للشاشة التالية', (tester) async {
    await tester.pumpWidget(const WensaApp());
    await tester.pump();
    expect(find.text('ونسة'), findsWidgets);
    expect(find.text('WENSA'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('language_placeholder')), findsOneWidget);

    // تفكيك الشجرة قبل نهاية الاختبار
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
