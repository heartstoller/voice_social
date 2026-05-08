import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart';
import '../supabase/supabase_config.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _client = SupabaseConfig.client;

  AppUser? _user;
  bool _isLoading = true;
  String? _error;
  bool _isSupabaseReady = false;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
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

    _client.auth.onAuthStateChange.listen((data) async {
      final supabaseUser = data.session?.user;
      if (supabaseUser != null) {
        await _fetchOrCreateUser(supabaseUser);
      } else {
        _user = null;
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  Future<void> _fetchOrCreateUser(User supabaseUser) async {
    try {
      final response = await _client
          .from('users')
          .select()
          .eq('id', supabaseUser.id)
          .maybeSingle();

      if (response != null) {
        _user = AppUser.fromSupabase(response);
        await _updateLastLogin(supabaseUser.id);
      } else {
        _user = await _createUser(supabaseUser);
      }
    } catch (e) {
      _error = e.toString();
      _user = AppUser(
        id: supabaseUser.id,
        email: supabaseUser.email ?? '',
        displayName: supabaseUser.userMetadata?['display_name'] ?? 'User',
        createdAt: DateTime.now(),
      );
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

  Future<AppUser> _createUser(User supabaseUser) async {
    final now = DateTime.now().toIso8601String();
    final displayName = supabaseUser.userMetadata?['display_name'] ?? 'User';

    final newUser = AppUser(
      id: supabaseUser.id,
      email: supabaseUser.email ?? '',
      displayName: displayName,
      photoUrl: supabaseUser.userMetadata?['avatar_url'],
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );

    await _client.from('users').insert(newUser.toSupabase());

    return newUser;
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'display_name': displayName},
      );

      if (response.user != null) {
        return true;
      }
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
      await _client.auth.signInWithPassword(email: email, password: password);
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
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    String? displayName,
    String? bio,
    String? photoUrl,
  }) async {
    if (_user == null) return;

    try {
      final updates = <String, dynamic>{};

      if (displayName != null) updates['displayName'] = displayName;
      if (bio != null) updates['bio'] = bio;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      if (updates.isNotEmpty) {
        await _client.from('users').update(updates).eq('id', _user!.id);
        _user = _user!.copyWith(
          displayName: displayName,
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

  String _getAuthErrorMessage(dynamic e) {
    final message = e.toString().toLowerCase();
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
    return 'An error occurred. Please try again';
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
