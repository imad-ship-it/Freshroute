import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

  String? _userId;
  String? _userName;
  String? _userEmail;
  String? _role;
  bool _isLoading = false;

  String? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get role => _role;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _userId != null;
  bool get isFarmer => _role == 'Farmer';

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final session = _supabase.auth.currentSession;
    if (session != null) {
      final user = session.user;
      _userId = user.id;
      _userEmail = user.email;

      // Get extra info from users table
      final data = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      _userName = data['name'];
      _role = data['role'];
      notifyListeners();
    }
  }

  Future<void> login(String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user!;
      _userId = user.id;
      _userEmail = user.email;

      // Get role and name from database instead of trusting login screen
      final data = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      _userName = data['name'];
      _role = data['role']; // role comes from database now!

    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }
  Future<bool> hasVendorProfile() async {
  try {
    final data = await _supabase
        .from('vendor_profiles')
        .select()
        .eq('user_id', _userId ?? '')
        .maybeSingle();
    return data != null;
  } catch (e) {
    return false;
  }
}
  Future<void> signup(String name, String email, String password, String role) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user!;

      // Save extra info to users table
      await _supabase.from('users').insert({
        'id': user.id,
        'name': name,
        'email': email,
        'role': role,
      });

      _userId = user.id;
      _userName = name;
      _userEmail = email;
      _role = role;

    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    _userId = null;
    _userName = null;
    _userEmail = null;
    _role = null;
    notifyListeners();
  }
}