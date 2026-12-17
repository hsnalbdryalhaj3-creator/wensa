import 'package:flutter_test/flutter_test.dart';
import 'package:wensa/main.dart';

void main() {
  testWidgets('التطبيق يعرض اسم ونسة', (tester) async {
    await tester.pumpWidget(const WensaApp());
    expect(find.text('ونسة'), findsWidgets);
  });
}
