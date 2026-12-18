import 'package:flutter/material.dart';
import '../../core/fade_route.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/auth_service.dart';
import '../../shared/widgets/wensa_logo.dart';
import '../onboarding/profile_placeholder_screen.dart';
import 'forgot_password_screen.dart';

/// شاشة إنشاء الحساب / تسجيل الدخول (بريد وكلمة مرور) - تصميم معتمد.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _signUp = true;
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _setMode(bool signUp) {
    if (_signUp == signUp) return;
    setState(() {
      _signUp = signUp;
      _error = null;
      _confirm.clear();
    });
    _formKey.currentState?.reset();
  }

  Future<void> _submit() async {
    final s = S.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final nav = Navigator.of(context);
    try {
      final email = _email.text.trim();
      if (_signUp) {
        await AuthService.signUp(email, _pass.text);
      } else {
        await AuthService.signIn(email, _pass.text);
      }
      if (!mounted) return;
      nav.pushReplacement(fadeRoute(const ProfilePlaceholderScreen()));
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = s.authError(e.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) {
    OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF6E6F85)),
      filled: true,
      fillColor: AppColors.card,
      suffixIcon: suffix,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: border(Colors.transparent, 1.5),
      enabledBorder: border(Colors.transparent, 1.5),
      focusedBorder: border(AppColors.primary, 1.5),
      errorBorder: border(AppColors.error, 1.5),
      focusedErrorBorder: border(AppColors.error, 1.5),
      errorStyle: const TextStyle(color: AppColors.error),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 14, color: AppColors.textSecondary)),
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Align(
            alignment: const Alignment(0, -1.3),
            child: Container(
              width: 420,
              height: 420,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x477139D8), Color(0x007139D8)],
                  stops: [0.0, 0.68],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: WensaLogo(size: 64)),
                    const SizedBox(height: 20),
                    Text(
                      s.welcome,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _signUp ? s.welcomeSignUp : s.welcomeSignIn,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 32),
                    _Tabs(
                      signUp: _signUp,
                      signUpLabel: s.tabSignUp,
                      signInLabel: s.tabSignIn,
                      onChanged: _setMode,
                    ),
                    const SizedBox(height: 24),
                    _label(s.email),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.email],
                      style: const TextStyle(fontSize: 16),
                      decoration: _decoration('name@example.com'),
                      validator: (v) {
                        final t = (v ?? '').trim();
                        final ok =
                            RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t);
                        return ok ? null : s.invalidEmail;
                      },
                    ),
                    const SizedBox(height: 16),
                    _label(s.password),
                    TextFormField(
                      controller: _pass,
                      obscureText: _obscure,
                      style: const TextStyle(fontSize: 16),
                      autofillHints: [
                        _signUp
                            ? AutofillHints.newPassword
                            : AutofillHints.password
                      ],
                      decoration: _decoration(
                        s.passwordHint,
                        suffix: IconButton(
                          tooltip:
                              _obscure ? s.showPassword : s.hidePassword,
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) =>
                          (v ?? '').length >= 8 ? null : s.passwordShort,
                    ),
                    if (!_signUp)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: _loading
                              ? null
                              : () => Navigator.of(context).push(fadeRoute(
                                  ForgotPasswordScreen(
                                      initialEmail: _email.text.trim()))),
                          child: Text(
                            s.forgotLink,
                            style: const TextStyle(
                                color: AppColors.gold,
                                fontSize: 14,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    if (_signUp) ...[
                      const SizedBox(height: 16),
                      _label(s.confirmPassword),
                      TextFormField(
                        controller: _confirm,
                        obscureText: _obscure,
                        style: const TextStyle(fontSize: 16),
                        decoration: _decoration(s.confirmHint),
                        validator: (v) =>
                            v == _pass.text ? null : s.passwordMismatch,
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.error, fontSize: 14, height: 1.6),
                      ),
                    ],
                    const SizedBox(height: 28),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                      ),
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            )
                          : Text(
                              _signUp ? s.tabSignUp : s.tabSignIn,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.signUp,
    required this.signUpLabel,
    required this.signInLabel,
    required this.onChanged,
  });

  final bool signUp;
  final String signUpLabel;
  final String signInLabel;
  final ValueChanged<bool> onChanged;

  Widget _tab(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _tab(signUpLabel, signUp, () => onChanged(true)),
          const SizedBox(width: 4),
          _tab(signInLabel, !signUp, () => onChanged(false)),
        ],
      ),
    );
  }
}
