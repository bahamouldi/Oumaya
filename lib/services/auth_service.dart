import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'data_service.dart';

class AuthService {
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._();
  AuthService._();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('currentUserId');
    if (userId != null) {
      _currentUser = DataService.instance.getUserById(userId);
    }
  }

  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final user = DataService.instance.getUserByEmail(email);
    if (user == null) throw Exception('Aucun compte trouvé avec cet email.');
    if (user.passwordHash != password) throw Exception('Mot de passe incorrect.');
    if (!user.isActive) throw Exception('Compte désactivé. Contactez le support.');
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentUserId', user.id);
    return user;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (DataService.instance.getUserByEmail(email) != null) {
      throw Exception('Un compte existe déjà avec cet email.');
    }
    final user = UserModel(
      id: _generateId(),
      name: name,
      email: email,
      passwordHash: password,
      role: role,
      phone: phone,
      createdAt: DateTime.now(),
    );
    await DataService.instance.upsertUser(user);
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentUserId', user.id);
    return user;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUserId');
  }

  Future<void> updateProfile({String? name, String? phone}) async {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(name: name, phone: phone);
    await DataService.instance.upsertUser(updated);
    _currentUser = updated;
  }

  String _generateId() {
    final rng = Random();
    return 'user_${DateTime.now().millisecondsSinceEpoch}_${rng.nextInt(9999)}';
  }
}
