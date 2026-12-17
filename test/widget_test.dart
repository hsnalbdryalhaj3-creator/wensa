import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wensa/core/app_controller.dart';
import 'package:wensa/main.dart';

void main() {
  testWidgets('البداية ثم اختيار اللغة وتبديلها', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(WensaApp(controller: AppController(prefs)));
    await tester.pump();
    expect(find.text('ونسة'), findsWidgets);
    expect(find.text('WENSA'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('اختر لغتك'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('شاشة التسجيل تظهر بعد اختيار اللغة المحفوظ', (tester) async {
    SharedPreferences.setMockInitialValues({'app_language': 'ar'});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(WensaApp(controller: AppController(prefs)));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('أهلاً بك في ونسة'), findsOneWidget);
    expect(find.text('إنشاء حساب'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
