import 'package:supabase_flutter/supabase_flutter.dart';

enum AuthError {
  backendNotConfigured,
  invalidCredentials,
  emailTaken,
  weakPassword,
  rateLimited,
  confirmationRequired,
  network,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.error);
  final AuthError error;
}

/// غلاف بسيط حول مصادقة Supabase. لا يعمل إلا إذا تمت تهيئة الخادم فعلاً.
class AuthService {
  static bool ready = false;

  static SupabaseClient get _client => Supabase.instance.client;

  static bool get isSignedIn => ready && _client.auth.currentSession != null;
  static String? get email => ready ? _client.auth.currentUser?.email : null;

  static Future<void> signUp(String email, String password) async {
    if (!ready) throw const AuthFailure(AuthError.backendNotConfigured);
    try {
      final res = await _client.auth.signUp(email: email, password: password);
      if (res.session == null) {
        // تأكيد البريد ما زال مفعّلاً في Supabase
        throw const AuthFailure(AuthError.confirmationRequired);
      }
    } on AuthFailure {
      rethrow;
    } on AuthException catch (e) {
      throw AuthFailure(_map(e.message));
    } catch (_) {
      throw const AuthFailure(AuthError.network);
    }
  }

  static Future<void> signIn(String email, String password) async {
    if (!ready) throw const AuthFailure(AuthError.backendNotConfigured);
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      throw AuthFailure(_map(e.message));
    } catch (_) {
      throw const AuthFailure(AuthError.network);
    }
  }

  static Future<void> signOut() async {
    if (!ready) return;
    await _client.auth.signOut();
  }

  static AuthError _map(String message) {
    final m = message.toLowerCase();
    if (m.contains('already')) return AuthError.emailTaken;
    if (m.contains('invalid login') || m.contains('invalid credentials')) {
      return AuthError.invalidCredentials;
    }
    if (m.contains('rate limit') || m.contains('too many')) {
      return AuthError.rateLimited;
    }
    if (m.contains('password')) return AuthError.weakPassword;
    return AuthError.unknown;
  }
}
