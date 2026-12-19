import 'package:flutter/material.dart';
import '../../data/auth_service.dart';
import '../../data/profile_service.dart';

/// نصوص بسيطة بلغتين. تُستبدل لاحقاً بنظام ترجمة كامل عند كبر عدد النصوص.
class S {
  const S(this.code);
  final String code;

  static S of(BuildContext context) =>
      S(Localizations.localeOf(context).languageCode);

  bool get _ar => code == 'ar';

  // البداية واللغة
  String get splashTagline =>
      _ar ? 'محادثات تجمعنا' : 'Conversations that bring us together';
  String get version => _ar ? 'الإصدار 0.1.0' : 'Version 0.1.0';
  String get chooseLanguage => _ar ? 'اختر لغتك' : 'Choose your language';
  String get chooseLanguageSub => _ar ? 'Choose your language' : 'اختر لغتك';
  String get languageHint => _ar
      ? 'يمكنك تغيير اللغة لاحقاً من الإعدادات'
      : 'You can change the language later in Settings';
  String get next => _ar ? 'متابعة' : 'Continue';

  // مؤقت قديم (يبقى لتوافق الملفات السابقة)
  String get authPlaceholder =>
      _ar ? 'شاشة التسجيل - قيد التصميم' : 'Sign-up screen - in design';

  // التسجيل
  String get welcome => _ar ? 'أهلاً بك في ونسة' : 'Welcome to Wensa';
  String get welcomeSignUp =>
      _ar ? 'أنشئ حسابك لتبدأ المحادثة' : 'Create your account to start chatting';
  String get welcomeSignIn => _ar
      ? 'سجّل دخولك لمتابعة محادثاتك'
      : 'Sign in to continue your conversations';
  String get tabSignUp => _ar ? 'إنشاء حساب' : 'Sign up';
  String get tabSignIn => _ar ? 'تسجيل الدخول' : 'Sign in';
  String get email => _ar ? 'البريد الإلكتروني' : 'Email';
  String get password => _ar ? 'كلمة المرور' : 'Password';
  String get confirmPassword =>
      _ar ? 'تأكيد كلمة المرور' : 'Confirm password';
  String get passwordHint => _ar ? '٨ أحرف على الأقل' : 'At least 8 characters';
  String get confirmHint =>
      _ar ? 'أعد كتابة كلمة المرور' : 'Re-enter your password';
  String get showPassword => _ar ? 'إظهار كلمة المرور' : 'Show password';
  String get hidePassword => _ar ? 'إخفاء كلمة المرور' : 'Hide password';

  String get invalidEmail =>
      _ar ? 'أدخل بريداً إلكترونياً صحيحاً' : 'Enter a valid email';
  String get passwordShort => _ar
      ? 'كلمة المرور يجب ألا تقل عن ٨ أحرف'
      : 'Password must be at least 8 characters';
  String get passwordMismatch =>
      _ar ? 'كلمتا المرور غير متطابقتين' : 'Passwords do not match';

  String authError(AuthError e) {
    switch (e) {
      case AuthError.backendNotConfigured:
        return _ar
            ? 'الخادم غير مهيّأ في هذه النسخة'
            : 'The server is not configured in this build';
      case AuthError.invalidCredentials:
        return _ar
            ? 'البريد أو كلمة المرور غير صحيحة'
            : 'Incorrect email or password';
      case AuthError.emailTaken:
        return _ar
            ? 'هذا البريد مسجّل من قبل، جرّب تسجيل الدخول'
            : 'This email is already registered, try signing in';
      case AuthError.weakPassword:
        return _ar ? 'كلمة المرور ضعيفة' : 'The password is too weak';
      case AuthError.rateLimited:
        return _ar
            ? 'محاولات كثيرة، حاول لاحقاً'
            : 'Too many attempts, try again later';
      case AuthError.confirmationRequired:
        return _ar
            ? 'تأكيد البريد ما زال مفعّلاً في الخادم. عطّله من إعدادات Supabase'
            : 'Email confirmation is still enabled on the server';
      case AuthError.invalidCode:
        return _ar
            ? 'الرمز غير صحيح أو انتهت صلاحيته'
            : 'The code is incorrect or has expired';
      case AuthError.samePassword:
        return _ar
            ? 'اختر كلمة مرور مختلفة عن القديمة'
            : 'Choose a password different from the old one';
      case AuthError.network:
        return _ar
            ? 'تعذّر الاتصال، تحقق من الإنترنت'
            : 'Could not connect, check your internet';
      case AuthError.unknown:
        return _ar ? 'حدث خطأ غير متوقع' : 'Something went wrong';
    }
  }

  // نسيت كلمة المرور
  String get forgotLink => _ar ? 'نسيت كلمة المرور؟' : 'Forgot password?';
  String get forgotSub => _ar
      ? 'أدخل بريدك الإلكتروني وسنرسل لك رمزاً من ٦ أرقام'
      : 'Enter your email and we will send you a 6-digit code';
  String get sendCode => _ar ? 'إرسال الرمز' : 'Send code';
  String get spamHint => _ar
      ? 'إن لم يصلك الرمز خلال دقيقة، تحقق من مجلد الرسائل غير المرغوبة'
      : 'If the code does not arrive within a minute, check your spam folder';
  String get enterCode => _ar ? 'أدخل الرمز' : 'Enter the code';
  String get codeSentTo => _ar ? 'أرسلنا رمزاً إلى' : 'We sent a code to';
  String resendIn(int sec) {
    final m = (sec ~/ 60).toString();
    final r = (sec % 60).toString().padLeft(2, '0');
    return _ar ? 'إعادة الإرسال بعد $m:$r' : 'Resend in $m:$r';
  }

  String get resend => _ar ? 'إعادة إرسال الرمز' : 'Resend code';
  String get codeResent => _ar ? 'تم إرسال رمز جديد' : 'A new code was sent';
  String get codeIncomplete =>
      _ar ? 'أدخل الرمز المكوّن من ٦ أرقام' : 'Enter the 6-digit code';
  String get newPassword => _ar ? 'كلمة المرور الجديدة' : 'New password';
  String get changePassword => _ar ? 'تغيير كلمة المرور' : 'Change password';

  // الملف الشخصي
  String get profileTitle =>
      _ar ? 'أنشئ ملفك الشخصي' : 'Create your profile';
  String get profileSub => _ar
      ? 'هكذا سيراك أصدقاؤك في ونسة'
      : 'This is how friends will see you on Wensa';
  String get avatarHint => _ar
      ? 'الصورة اختيارية، وتُضغط تلقائياً لتوفير البيانات'
      : 'Photo is optional and is compressed to save data';
  String get pickPhoto => _ar ? 'اختيار صورة' : 'Choose a photo';
  String get nameLabel => _ar ? 'الاسم' : 'Name';
  String get nameHint => _ar ? 'اسمك الظاهر للآخرين' : 'Your display name';
  String get usernameLabel => _ar ? 'اسم المستخدم' : 'Username';
  String get usernameRules => _ar
      ? 'أحرف إنجليزية وأرقام و _ فقط (٣ إلى ٢٠)'
      : 'English letters, numbers and _ only (3 to 20)';
  String get checking => _ar ? 'جارٍ التحقق...' : 'Checking...';
  String get available => _ar ? 'متاح' : 'Available';
  String get usernameTaken =>
      _ar ? 'اسم المستخدم مأخوذ، جرّب غيره' : 'Username is taken, try another';
  String get checkFailed =>
      _ar ? 'تعذّر التحقق، تحقق من الإنترنت' : 'Could not check, check your internet';
  String get phoneLabel => _ar ? 'رقم الهاتف' : 'Phone number';
  String get optional => _ar ? '(اختياري)' : '(optional)';
  String get phoneNote => _ar
      ? 'لا يُستخدم للتحقق أو الدخول حالياً'
      : 'Not used for verification or sign-in for now';
  String get saveContinue => _ar ? 'حفظ ومتابعة' : 'Save and continue';
  String get nameInvalid => _ar
      ? 'أدخل اسمك (٢ إلى ٤٠ حرفاً)'
      : 'Enter your name (2 to 40 characters)';
  String get usernameInvalid => _ar
      ? 'اسم المستخدم من ٣ إلى ٢٠ حرفاً: إنجليزية وأرقام و _'
      : 'Username: 3 to 20 characters, English letters, numbers and _';
  String get phoneInvalid =>
      _ar ? 'رقم الهاتف غير صحيح' : 'Invalid phone number';
  String get gateError => _ar
      ? 'تعذّر تحميل ملفك، تحقق من الإنترنت'
      : 'Could not load your profile, check your internet';
  String get retry => _ar ? 'إعادة المحاولة' : 'Retry';
  String get homePending => _ar
      ? 'الصفحة الرئيسية للمحادثات قيد التصميم'
      : 'The chats home screen is in design';

  String profileError(ProfileError e) {
    switch (e) {
      case ProfileError.usernameTaken:
        return usernameTaken;
      case ProfileError.imageFailed:
        return _ar
            ? 'تعذّر رفع الصورة، جرّب صورة أخرى'
            : 'Could not upload the photo, try another one';
      case ProfileError.network:
        return _ar
            ? 'تعذّر الحفظ، تحقق من الإنترنت'
            : 'Could not save, check your internet';
    }
  }

  // بعد الدخول (مؤقت)
  String get profilePlaceholder =>
      _ar ? 'شاشة الملف الشخصي - قيد التصميم' : 'Profile screen - in design';
  String signedInAs(String email) =>
      _ar ? 'سُجّل الدخول بـ $email' : 'Signed in as $email';
  String get signOut => _ar ? 'تسجيل الخروج' : 'Sign out';
}
