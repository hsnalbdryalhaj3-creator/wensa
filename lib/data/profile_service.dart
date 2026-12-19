import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';

enum ProfileError { usernameTaken, imageFailed, network }

class ProfileFailure implements Exception {
  const ProfileFailure(this.error);
  final ProfileError error;
}

class Profile {
  const Profile({
    required this.id,
    required this.username,
    required this.displayName,
    this.phone,
    this.avatarUrl,
    this.isVerified = false,
    this.isAdmin = false,
  });

  final String id;
  final String username;
  final String displayName;
  final String? phone;
  final String? avatarUrl;
  final bool isVerified;
  final bool isAdmin;

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: m['id'] as String,
        username: m['username'] as String,
        displayName: m['display_name'] as String,
        phone: m['phone'] as String?,
        avatarUrl: m['avatar_url'] as String?,
        isVerified: m['is_verified'] == true,
        isAdmin: m['is_admin'] == true,
      );
}

class ProfileService {
  static SupabaseClient get _c => Supabase.instance.client;

  static String get _uid {
    final id = AuthService.ready ? _c.auth.currentUser?.id : null;
    if (id == null) throw const ProfileFailure(ProfileError.network);
    return id;
  }

  /// ملفي الشخصي، أو null إن لم يُنشأ بعد.
  static Future<Profile?> myProfile() async {
    try {
      final row =
          await _c.from('profiles').select().eq('id', _uid).maybeSingle();
      return row == null ? null : Profile.fromMap(row);
    } on ProfileFailure {
      rethrow;
    } catch (_) {
      throw const ProfileFailure(ProfileError.network);
    }
  }

  static Future<bool> isUsernameAvailable(String username) async {
    try {
      final row = await _c
          .from('profiles')
          .select('id')
          .eq('username', username)
          .maybeSingle();
      return row == null || row['id'] == _uid;
    } on ProfileFailure {
      rethrow;
    } catch (_) {
      throw const ProfileFailure(ProfileError.network);
    }
  }

  static Future<Profile> createProfile({
    required String username,
    required String displayName,
    String? phone,
    Uint8List? avatarBytes,
    String avatarExt = 'jpg',
  }) async {
    final uid = _uid;
    try {
      String? avatarUrl;
      if (avatarBytes != null) {
        final path = '$uid/avatar.$avatarExt';
        final type = avatarExt == 'png'
            ? 'image/png'
            : avatarExt == 'webp'
                ? 'image/webp'
                : 'image/jpeg';
        try {
          await _c.storage.from('avatars').uploadBinary(
                path,
                avatarBytes,
                fileOptions: FileOptions(contentType: type, upsert: true),
              );
        } on StorageException {
          throw const ProfileFailure(ProfileError.imageFailed);
        }
        final base = _c.storage.from('avatars').getPublicUrl(path);
        avatarUrl = '$base?v=${DateTime.now().millisecondsSinceEpoch}';
      }
      final row = await _c
          .from('profiles')
          .insert({
            'id': uid,
            'username': username,
            'display_name': displayName,
            'phone': phone,
            'avatar_url': avatarUrl,
          })
          .select()
          .single();
      return Profile.fromMap(row);
    } on ProfileFailure {
      rethrow;
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        throw const ProfileFailure(ProfileError.usernameTaken);
      }
      throw const ProfileFailure(ProfileError.network);
    } catch (_) {
      throw const ProfileFailure(ProfileError.network);
    }
  }
}
