import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../data/auth_repository.dart';
import '../../../core/models/app_user.dart';

class AuthController extends ChangeNotifier {
  final AuthRepository _repository;

  AuthController({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;
  AppUser? _currentUser;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AppUser? get currentUser => _currentUser;

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      if (email.trim().isEmpty || password.trim().isEmpty) {
        throw Exception('Por favor ingresa correo y contraseña');
      }

      if (!email.trim().endsWith('@tese.edu.mx') && !email.trim().endsWith('@gmail.com')) {
        throw Exception('Ingresa un correo válido (@tese.edu.mx)');
      }

      await _repository.signIn(
        email: email.trim(),
        password: password.trim(),
      );

      _currentUser = await _repository.currentUserModel;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.signOut();
    _currentUser = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}