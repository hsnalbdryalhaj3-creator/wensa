import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/fade_route.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/validators.dart';
import '../../data/profile_service.dart';
import '../../shared/widgets/wensa_input.dart';
import 'me_screen.dart';

enum _UserCheck { idle, checking, available, taken, error }

/// شاشة إنشاء الملف الشخصي - تصميم معتمد.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _phone = TextEditingController();

  Uint8List? _avatar;
  String _avatarExt = 'jpg';
  Timer? _debounce;
  int _token = 0;
  _UserCheck _check = _UserCheck.idle;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _username.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (x == null) return;
      final bytes = await x.readAsBytes();
      final n = x.name.toLowerCase();
      if (!mounted) return;
      setState(() {
        _avatar = bytes;
        _avatarExt = n.endsWith('.png')
            ? 'png'
            : n.endsWith('.webp')
                ? 'webp'
                : 'jpg';
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() =>
          _error = S.of(context).profileError(ProfileError.imageFailed));
    }
  }

  void _onUsernameChanged(String u) {
    _debounce?.cancel();
    _error = null;
    if (!usernameRegex.hasMatch(u)) {
      setState(() => _check = _UserCheck.idle);
      return;
    }
    setState(() => _check = _UserCheck.checking);
    final token = ++_token;
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final ok = await ProfileService.isUsernameAvailable(u);
        if (!mounted || token != _token) return;
        setState(() => _check = ok ? _UserCheck.available : _UserCheck.taken);
      } on ProfileFailure {
        if (!mounted || token != _token) return;
        setState(() => _check = _UserCheck.error);
      }
    });
  }

  Future<void> _submit() async {
    final s = S.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final u = _username.text;
    if (!usernameRegex.hasMatch(u)) {
      setState(() => _error = s.usernameInvalid);
      return;
    }
    if (_check == _UserCheck.taken) {
      setState(() => _error = s.usernameTaken);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final nav = Navigator.of(context);
    try {
      final phone = _phone.text.trim();
      final profile = await ProfileService.createProfile(
        username: u,
        displayName: _name.text.trim(),
        phone: phone.isEmpty ? null : phone,
        avatarBytes: _avatar,
        avatarExt: _avatarExt,
      );
      if (!mounted) return;
      nav.pushAndRemoveUntil(
          fadeRoute(MeScreen(profile: profile)), (route) => false);
    } on ProfileFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = s.profileError(e.error);
        if (e.error == ProfileError.usernameTaken) _check = _UserCheck.taken;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _statusLine(S s) {
    String text;
    Color color;
    switch (_check) {
      case _UserCheck.checking:
        text = s.checking;
        color = AppColors.textSecondary;
      case _UserCheck.available:
        text = s.available;
        color = const Color(0xFF7BD88F);
      case _UserCheck.taken:
        text = s.usernameTaken;
        color = AppColors.error;
      case _UserCheck.error:
        text = s.checkFailed;
        color = AppColors.error;
      case _UserCheck.idle:
        text = s.usernameRules;
        color = AppColors.textSecondary;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(text, style: TextStyle(fontSize: 12, color: color)),
    );
  }

  Widget? _usernameSuffix() {
    switch (_check) {
      case _UserCheck.checking:
        return const Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: AppColors.textSecondary)),
        );
      case _UserCheck.available:
        return const Icon(Icons.check, color: Color(0xFF7BD88F));
      case _UserCheck.taken:
        return const Icon(Icons.close, color: AppColors.error);
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.profileTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(s.profileSub,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.textSecondary)),
                const SizedBox(height: 28),
                Center(
                  child: GestureDetector(
                    onTap: _loading ? null : _pickAvatar,
                    child: Semantics(
                      button: true,
                      label: s.pickPhoto,
                      child: SizedBox(
                        width: 116,
                        height: 116,
                        child: Stack(
                          children: [
                            Container(
                              width: 116,
                              height: 116,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.card,
                                border: Border.all(
                                    color: const Color(0xB3C9A34A), width: 2),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Color(0x597139D8),
                                      blurRadius: 36)
                                ],
                              ),
                              child: _avatar == null
                                  ? const Icon(Icons.person_outline,
                                      size: 54,
                                      color: AppColors.textSecondary)
                                  : Image.memory(_avatar!, fit: BoxFit.cover),
                            ),
                            PositionedDirectional(
                              bottom: 0,
                              end: 0,
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary,
                                  border: Border.all(
                                      color: AppColors.background, width: 3),
                                ),
                                child: const Icon(Icons.photo_camera_outlined,
                                    size: 18, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(s.avatarHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 22),
                FieldLabel(s.nameLabel),
                TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  maxLength: 40,
                  style: const TextStyle(fontSize: 16),
                  decoration: wensaInputDecoration(s.nameHint)
                      .copyWith(counterText: ''),
                  validator: (v) {
                    final n = (v ?? '').trim().length;
                    return n >= 2 && n <= 40 ? null : s.nameInvalid;
                  },
                ),
                const SizedBox(height: 16),
                FieldLabel(s.usernameLabel),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextFormField(
                    controller: _username,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(fontSize: 16),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[a-zA-Z0-9_]')),
                      LengthLimitingTextInputFormatter(20),
                      TextInputFormatter.withFunction(
                          (o, n) => n.copyWith(text: n.text.toLowerCase())),
                    ],
                    onChanged: _onUsernameChanged,
                    decoration: wensaInputDecoration('username',
                            suffix: _usernameSuffix())
                        .copyWith(
                      prefixIcon: const Align(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(start: 16, end: 4),
                          child: Text('@',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.gold)),
                        ),
                      ),
                    ),
                  ),
                ),
                _statusLine(s),
                const SizedBox(height: 16),
                FieldLabel('${s.phoneLabel} ${s.optional}'),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  style: const TextStyle(fontSize: 16),
                  decoration: wensaInputDecoration('+249 ...'),
                  validator: (v) {
                    final t = (v ?? '').trim();
                    return t.isEmpty || phoneRegex.hasMatch(t)
                        ? null
                        : s.phoneInvalid;
                  },
                ),
                const SizedBox(height: 8),
                Text(s.phoneNote,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF6E6F85))),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: AppColors.error, fontSize: 14, height: 1.6)),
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
                      : Text(s.saveContinue,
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
