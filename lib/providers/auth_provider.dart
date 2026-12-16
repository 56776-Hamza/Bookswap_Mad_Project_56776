import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// AuthProvider: Manages authentication state, active user profile, profile updates,
/// registration without auto-login, Google account selection, & DatabaseService persistence.
/// ---------------------------------------------------------------------------
class AuthProvider extends ChangeNotifier {
  AppUser _currentUser = const AppUser(
    id: 'u_xyz',
    name: 'XYZ',
    email: 'xyz@example.com',
    avatarUrl: '',
    city: 'Islamabad',
    ratingAvg: 4.8,
    swapCount: 25,
    listingCount: 4,
  );

  bool _isLoggedIn = false;

  AuthProvider() {
    _loadUserFromDatabase();
  }

  /// Load persisted user profile from DatabaseService
  Future<void> _loadUserFromDatabase() async {
    final db = await DatabaseService.instance;
    final savedUser = await db.getUser();
    if (savedUser != null) {
      _currentUser = savedUser;
      _isLoggedIn = true;
    } else {
      _isLoggedIn = false;
    }
    notifyListeners();
  }

  AppUser get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  /// Handles standard email/password login action
  Future<String?> login(String email, String password) async {
    final db = await DatabaseService.instance;
    final AppUser? matchedUser = await db.loginUserLocally(email.trim(), password);

    if (matchedUser != null) {
      _isLoggedIn = true;
      _currentUser = matchedUser;
      await db.saveUser(_currentUser);
      notifyListeners();
      return null; // Success
    }
    return "Invalid email or password. Please check your credentials or create an account.";
  }

  /// Registers user account in database WITHOUT auto-logging in,
  /// requiring the user to explicitly sign in afterwards.
  Future<String?> registerWithoutLogin(
    String name,
    String email,
    String password,
    String city, {
    String? avatarUrl,
  }) async {
    final db = await DatabaseService.instance;

    final newUser = AppUser(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      avatarUrl: (avatarUrl != null && avatarUrl.trim().isNotEmpty) ? avatarUrl.trim() : '',
      city: city.trim(),
      ratingAvg: 5.0,
      swapCount: 0,
      listingCount: 0,
    );

    final success = await db.registerUserLocally(email.trim(), password, newUser);
    if (success) {
      return null; // Registered successfully
    }
    return "Email is already registered. Please sign in.";
  }

  /// Standard register with auto-login (Legacy support)
  Future<String?> register(
    String name,
    String email,
    String password,
    String city, {
    String? avatarUrl,
  }) async {
    return registerWithoutLogin(name, email, password, city, avatarUrl: avatarUrl);
  }

  /// Handles Google sign-in with selected account details
  Future<void> loginWithSelectedGoogleAccount(String name, String email, String avatarUrl) async {
    final googleUser = AppUser(
      id: 'u_g_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      avatarUrl: avatarUrl,
      city: 'Islamabad',
      ratingAvg: 5.0,
      swapCount: 0,
      listingCount: 0,
    );

    _isLoggedIn = true;
    _currentUser = googleUser;
    final db = await DatabaseService.instance;
    await db.saveUser(_currentUser);
    notifyListeners();
  }

  /// Legacy default Google sign-in
  Future<void> loginWithGoogle() async {
    await loginWithSelectedGoogleAccount('Google User', 'google.user@gmail.com', '');
  }

  /// Handles user logout action
  Future<void> logout() async {
    _isLoggedIn = false;
    final db = await DatabaseService.instance;
    await db.removeUser();
    notifyListeners();
  }

  /// Updates current user profile details (Name, City, Avatar URL) & saves to database
  Future<void> updateProfile({String? name, String? city, String? avatarUrl}) async {
    _currentUser = _currentUser.copyWith(
      name: name ?? _currentUser.name,
      city: city ?? _currentUser.city,
      avatarUrl: avatarUrl ?? _currentUser.avatarUrl,
    );
    notifyListeners();
    final db = await DatabaseService.instance;
    await db.saveUser(_currentUser);
  }
}
