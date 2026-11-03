import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/user.dart';
import '../supabase/supabase_config.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _client = SupabaseConfig.client;

  AppUser? _user;
  User? _authUser;
  bool _isLoading = true;
  String? _error;
  bool _requiresProfileSetup = true;
  bool _isSupabaseReady = false;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _authUser != null;
  bool get needsProfileSetup => _requiresProfileSetup;
  String? get error => _error;
  bool get isSupabaseReady => _isSupabaseReady;

  AuthProvider() {
    _initAuth();
  }

  static bool _supabaseInitialized = false;

  static void setSupabaseReady(bool value) {
    _supabaseInitialized = value;
  }

  Future<void> _initAuth() async {
    _isSupabaseReady = _supabaseInitialized;

    if (!_isSupabaseReady) {
      _user = null;
      _isLoading = false;
      _error = 'Supabase not initialized';
      notifyListeners();
      return;
    }

    final session = _client.auth.currentSession;
    if (session?.user != null) {
      await _loadAuthenticatedUser(session!.user);
    } else {
      _isLoading = false;
      notifyListeners();
    }

    _client.auth.onAuthStateChange.listen((data) async {
      final supabaseUser = data.session?.user;
      if (supabaseUser != null) {
        await _loadAuthenticatedUser(supabaseUser);
      } else {
        _authUser = null;
        _user = null;
        _requiresProfileSetup = true;
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  Future<void> _loadAuthenticatedUser(User supabaseUser) async {
    try {
      _authUser = supabaseUser;

      final response = await _client
          .from('users')
          .select()
          .eq('id', supabaseUser.id)
          .maybeSingle();

      if (response != null && _isProfileComplete(response)) {
        _user = AppUser.fromSupabase(response);
        await _updateLastLogin(supabaseUser.id);
        _requiresProfileSetup = false;
      } else if (!_requiresProfileSetup) {
        // Profile was already completed (e.g. by completeProfile).
        // Don't undo it even if the DB query doesn't show it yet.
        // This can happen when updateUser triggers onAuthStateChange
        // before the DB write is fully propagated.
      } else {
        _user = null;
        _requiresProfileSetup = true;
      }
    } catch (e) {
      debugPrint('_loadAuthenticatedUser error: $e');
      _authUser = supabaseUser;
      if (!_requiresProfileSetup) {
        // Don't undo an already-completed profile
      } else {
        _user = null;
        _requiresProfileSetup = true;
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _updateLastLogin(String userId) async {
    try {
      await _client
          .from('users')
          .update({'lastLoginAt': DateTime.now().toIso8601String()})
          .eq('id', userId);
    } catch (e) {
      // ignore
    }
  }

  Future<bool> signUp({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        final sessionUser = response.session?.user ?? _client.auth.currentUser;
        if (sessionUser != null) {
          await _loadAuthenticatedUser(sessionUser);
        } else {
          // Some projects return a created user before issuing a session.
          // Keep local auth state so onboarding can continue.
          _authUser = response.user;
          _user = null;
          _requiresProfileSetup = true;
          _isLoading = false;
          notifyListeners();
        }

        return true;
      }
      _error = 'Signup failed: Supabase did not return a user.';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = _getAuthErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _loadAuthenticatedUser(response.user!);
      }
      return true;
    } catch (e) {
      _error = _getAuthErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    _authUser = null;
    _user = null;
    _requiresProfileSetup = true;
    notifyListeners();
  }

  Future<bool> completeProfile({
    required String displayName,
    required String username,
    String? profileImagePath,
    String? bio,
  }) async {
    if (_authUser == null) {
      throw StateError('You must be signed in to complete your profile.');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = AppUser(
        id: _authUser!.id,
        email: _authUser!.email ?? '',
        displayName: displayName,
        username: username,
        photoUrl: _user?.photoUrl,
        bio: bio,
        createdAt: _user?.createdAt ?? DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      await _client
          .from('users')
          .upsert(updatedUser.toSupabase(), onConflict: 'id');

      _user = updatedUser;
      _requiresProfileSetup = false;
      _isLoading = false;
      notifyListeners();

      // Non-blocking: try photo upload and auth update, but don't fail if they error
      try {
        String? photoUrl = updatedUser.photoUrl;
        if (profileImagePath != null) {
          try {
            photoUrl = await _uploadProfilePhoto(
              userId: _authUser!.id,
              localFilePath: profileImagePath,
            );
          } catch (uploadError) {
            debugPrint('Profile photo upload failed: $uploadError');
          }
        }

        if (photoUrl != updatedUser.photoUrl) {
          _user = updatedUser.copyWith(photoUrl: photoUrl);
          notifyListeners();
        }

        await _client.auth.updateUser(
          UserAttributes(
            data: {
              'display_name': displayName,
              'username': username,
              'avatar_url': photoUrl,
            },
          ),
        );
      } catch (e) {
        debugPrint('completeProfile post-save error (non-fatal): $e');
      }

      return true;
    } catch (e) {
      debugPrint('completeProfile error (fatal): $e');
      _error = _getAuthErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile({
    String? displayName,
    String? username,
    String? bio,
    String? photoUrl,
  }) async {
    if (_user == null) return;

    try {
      final updates = <String, dynamic>{};

      if (displayName != null) updates['displayName'] = displayName;
      if (username != null) updates['username'] = username;
      if (bio != null) updates['bio'] = bio;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      if (updates.isNotEmpty) {
        await _client.from('users').update(updates).eq('id', _user!.id);
        _user = _user!.copyWith(
          displayName: displayName,
          username: username,
          bio: bio,
          photoUrl: photoUrl,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> refreshUser() async {
    if (_authUser == null) return;
    try {
      final response = await _client
          .from('users')
          .select()
          .eq('id', _authUser!.id)
          .maybeSingle();
      if (response != null) {
        _user = AppUser.fromSupabase(response);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('refreshUser error: $e');
    }
  }

  Future<List<AppUser>> searchUsers(String query) async {
    if (query.isEmpty) return [];
    try {
      final results = await _client
          .from('users')
          .select()
          .or('username.ilike.%$query%,displayName.ilike.%$query%')
          .neq('id', _authUser?.id ?? '')
          .limit(20);
      return (results as List)
          .map((data) => AppUser.fromSupabase(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('searchUsers error: $e');
      return [];
    }
  }

  Future<String?> uploadProfilePhoto(String localFilePath) async {
    if (_user == null) return null;
    try {
      final photoUrl = await _uploadProfilePhoto(
        userId: _user!.id,
        localFilePath: localFilePath,
      );
      await _client
          .from('users')
          .update({'photoUrl': photoUrl})
          .eq('id', _user!.id);
      _user = _user!.copyWith(photoUrl: photoUrl);
      notifyListeners();
      return photoUrl;
    } catch (e) {
      debugPrint('uploadProfilePhoto error: $e');
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  String _getAuthErrorMessage(dynamic e) {
    final message = e.toString().toLowerCase();
    if (message.contains('signups not allowed')) {
      return 'Signup is disabled in Supabase project settings.';
    } else if (message.contains('email rate limit exceeded')) {
      return 'Too many signup attempts. Please wait and try again.';
    } else if (message.contains('user already registered')) {
      return 'This email is already registered. Try signing in.';
    }
    if (message.contains('already registered')) {
      return 'This email is already registered';
    } else if (message.contains('invalid email')) {
      return 'Invalid email address';
    } else if (message.contains('weak password')) {
      return 'Password is too weak';
    } else if (message.contains('disabled')) {
      return 'This account has been disabled';
    } else if (message.contains('invalid login credentials')) {
      return 'Invalid email or password';
    } else if (message.contains('too many requests')) {
      return 'Too many attempts. Please try again later';
    }
    return 'Error: ${e.toString()}';
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  bool _isProfileComplete(Map<String, dynamic> data) {
    final displayName = (data['displayName'] ?? '').toString().trim();
    final username = (data['username'] ?? '').toString().trim();
    // Photo and bio are optional; only displayName and username are required
    return displayName.isNotEmpty && username.isNotEmpty;
  }

  Future<String> _uploadProfilePhoto({
    required String userId,
    required String localFilePath,
  }) async {
    final source = File(localFilePath);
    if (!await source.exists()) {
      throw StateError('Selected profile image was not found.');
    }

    final ext = localFilePath.contains('.')
        ? localFilePath.split('.').last.toLowerCase()
        : 'jpg';

    final dir = await getTemporaryDirectory();
    final cachedFile = File('${dir.path}/avatar_upload.$ext');
    if (await cachedFile.exists()) await cachedFile.delete();
    await source.copy(cachedFile.path);

    if (!await cachedFile.exists()) {
      throw StateError('Failed to prepare profile image for upload.');
    }

    final storagePath = 'users/$userId/avatar.$ext';

    await _client.storage
        .from('avatars')
        .upload(
          storagePath,
          cachedFile,
          fileOptions: const FileOptions(upsert: true),
        );

    try {
      await cachedFile.delete();
    } catch (_) {}

    return _client.storage.from('avatars').getPublicUrl(storagePath);
  }
}
