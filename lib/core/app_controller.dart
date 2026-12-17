import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// حالة التطبيق العامة: اللغة المختارة وهل اعتمدها المستخدم.
class AppController extends ChangeNotifier {
  AppController(this._prefs) {
    final saved = _prefs.getString(_key);
    _hasChosen = saved == 'ar' || saved == 'en';
    _locale = Locale(_hasChosen ? saved! : 'ar');
  }

  static const _key = 'app_language';
  final SharedPreferences _prefs;
  late Locale _locale;
  late bool _hasChosen;

  Locale get locale => _locale;
  bool get hasChosenLanguage => _hasChosen;

  /// معاينة فورية للغة (تنعكس الواجهة) دون حفظ.
  void previewLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  /// اعتماد اللغة الحالية وحفظها على الجهاز.
  Future<void> confirmLanguage() async {
    await _prefs.setString(_key, _locale.languageCode);
    _hasChosen = true;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope غير موجود في الشجرة');
    return scope!.notifier!;
  }
}
