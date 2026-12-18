import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/fade_route.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/auth_service.dart';
import '../../shared/widgets/wensa_input.dart';
import '../onboarding/profile_placeholder_screen.dart';

/// الخطوة 2: إدخال الرمز وكلمة المرور الجديدة.
class ResetCodeScreen extends StatefulWidget {
  const ResetCodeScreen({super.key, required this.email});

  final String email;

  @override
  State<ResetCodeScreen> createState() => _ResetCodeScreenState();
}

class _ResetCodeScreenState extends State<ResetCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _codeFocus = FocusNode();

  Timer? _timer;
  int _seconds = 45;
  bool _obscure = true;
  bool _loading = false;
  bool _verified = false; // الرمز استُهلك بنجاح؛ لا نعيد التحقق عند إعادة المحاولة
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
    _codeFocus.addListener(() => setState(() {}));
    _startTimer(initial: true);
  }

  void _startTimer({bool initial = false}) {
    _timer?.cancel();
    if (!initial) setState(() => _seconds = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_seconds <= 1) {
        t.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _pass.dispose();
    _confirm.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  Future<void> _resend() async {
    if (_seconds > 0) return;
    final s = S.of(context);
    setState(() {
      _error = null;
      _info = null;
    });
    try {
      await AuthService.sendRecoveryCode(widget.email);
      if (!mounted) return;
      _code.clear();
      _verified = false;
      _startTimer();
      setState(() => _info = s.codeResent);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = s.authError(e.error));
    }
  }

  Future<void> _submit() async {
    final s = S.of(context);
    if (_code.text.length != 6) {
      setState(() {
        _error = s.codeIncomplete;
        _info = null;
      });
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
      _info = null;
    });
    final nav = Navigator.of(context);
    try {
      if (!_verified) {
        await AuthService.verifyRecoveryCode(widget.email, _code.text);
        _verified = true;
      }
      await AuthService.setNewPassword(_pass.text);
      if (!mounted) return;
      nav.pushAndRemoveUntil(
          fadeRoute(const ProfilePlaceholderScreen()), (route) => false);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = s.authError(e.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _codeBoxes() {
    final text = _code.text;
    final activeIndex = text.length > 5 ? 5 : text.length;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (i) {
              final active = _codeFocus.hasFocus && i == activeIndex;
              return Container(
                width: 46,
                height: 58,
                margin: EdgeInsets.only(left: i == 0 ? 0 : 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active ? AppColors.primary : Colors.transparent,
                    width: 1.5,
                  ),
                  boxShadow: active
                      ? const [
                          BoxShadow(
                              color: Color(0x597139D8), blurRadius: 16)
                        ]
                      : const [],
                ),
                child: Text(
                  i < text.length ? text[i] : '',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w700),
                ),
              );
            }),
          ),
          // حقل إدخال شفاف يستقبل الكتابة واللمس فوق الخانات
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _code,
                focusNode: _codeFocus,
                keyboardType: TextInputType.number,
                maxLength: 6,
                showCursor: false,
                enableInteractiveSelection: false,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    counterText: '', border: InputBorder.none),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: HeroIcon(Icons.mail_outline)),
                const SizedBox(height: 24),
                Text(
                  s.enterCode,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  s.codeSentTo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 15, color: AppColors.textSecondary),
                ),
                Text(
                  widget.email,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 24),
                _codeBoxes(),
                const SizedBox(height: 12),
                Center(
                  child: _seconds > 0
                      ? Text(s.resendIn(_seconds),
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary))
                      : TextButton(
                          onPressed: _resend,
                          child: Text(s.resend,
                              style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w700)),
                        ),
                ),
                const SizedBox(height: 12),
                FieldLabel(s.newPassword),
                TextFormField(
                  controller: _pass,
                  obscureText: _obscure,
                  style: const TextStyle(fontSize: 16),
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: wensaInputDecoration(
                    s.passwordHint,
                    suffix: IconButton(
                      tooltip: _obscure ? s.showPassword : s.hidePassword,
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) =>
                      (v ?? '').length >= 8 ? null : s.passwordShort,
                ),
                const SizedBox(height: 16),
                FieldLabel(s.confirmPassword),
                TextFormField(
                  controller: _confirm,
                  obscureText: _obscure,
                  style: const TextStyle(fontSize: 16),
                  decoration: wensaInputDecoration(s.confirmHint),
                  validator: (v) =>
                      v == _pass.text ? null : s.passwordMismatch,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: AppColors.error, fontSize: 14, height: 1.6)),
                ],
                if (_info != null) ...[
                  const SizedBox(height: 16),
                  Text(_info!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Color(0xFF7BD88F), fontSize: 14)),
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
                              strokeWidth: 2.5, color: Colors.white))
                      : Text(s.changePassword,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
