import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? get currentUser => AuthService.instance.currentUser;
  bool get isLoggedIn => AuthService.instance.isLoggedIn;
  bool get isClient => currentUser?.role == 'client';
  bool get isPro => currentUser?.role == 'professional';

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await AuthService.instance.login(email, password);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await AuthService.instance.register(
        name: name,
        email: email,
        password: password,
        role: role,
        phone: phone,
      );
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await AuthService.instance.logout();
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? phone}) async {
    await AuthService.instance.updateProfile(name: name, phone: phone);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
