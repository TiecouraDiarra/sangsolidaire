// 📁 lib/providers/auth_provider.dart (version avec logs)

import 'package:flutter/material.dart';
import 'package:sangsolidaire/models/user.dart';
import 'package:sangsolidaire/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  AppUser? _user;
  bool _isLoading = false;
  String? _error;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _authService.user.listen((AppUser? newUser) {
      print('🔄 AuthProvider: newUser = $newUser');
      _user = newUser;
      notifyListeners();
    });
  }

  Future<AppUser?> signIn(String email, String password) async {
    _setLoading(true);
    _error = null;

    try {
      final user = await _authService.signInWithEmail(email, password);
      _user = user;
      print('✅ Connexion réussie: ${user?.fullName}');
      return user;
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      print('❌ Erreur connexion: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<AppUser?> register(String email, String password, Map<String, dynamic> userData) async {
    _setLoading(true);
    _error = null;

    try {
      final user = await _authService.registerWithEmail(email, password, userData);
      _user = user;
      print('✅ Inscription réussie: ${user?.fullName}');
      return user;
    } catch (e) {
      _error = 'Erreur d\'inscription: $e';
      print('❌ Erreur inscription: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _user = null;
      print('✅ Déconnexion réussie');
    } catch (e) {
      print('❌ Erreur déconnexion: $e');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}