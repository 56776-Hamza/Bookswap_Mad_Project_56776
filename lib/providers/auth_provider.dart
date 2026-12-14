import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// AuthProvider: Manages authentication state, current user profile, and edits
/// Integrated with DatabaseService for local user data persistence.
/// ---------------------------------------------------------------------------
class AuthProvider extends ChangeNotifier {
  AppUser _currentUser = const AppUser(
    id: 'u_xyz',
    name: 'XYZ',
    email: 'xyz@example.com',
    avatarUrl: 'https://i.pravatar.cc/300?img=11',
    city: 'Islamabad',
    ratingAvg: 4.8,
    swapCount: 25,
    listingCount: 12,
  );

  bool _isLoggedIn = false;

  AuthProvider() {
    _loadUserFromDatabase();
  }

  /// Load persisted user profile from DatabaseService
  Future<void> _loadUserFromDatabase() async {
    final db = await DatabaseService.instance;
    await db.getThemeMode(); // Just dummy await to init pref
    // We check if db_user exists to keep them logged in
    final u = await db.getUser();
    if (u.id != 'u_xyz' || u.email != 'xyz@example.com') { // If it's a real user
      _currentUser = u;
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
    return "Invalid email or password"; // Error message
  }

  /// Handles user registration
  Future<String?> register(String name, String email, String password, String city) async {
    final db = await DatabaseService.instance;

    final newUser = AppUser(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      avatarUrl: 'https://i.pravatar.cc/150?img=${DateTime.now().second % 70}',
      city: city.trim(),
      ratingAvg: 5.0,
      swapCount: 0,
      listingCount: 0,
    );

    final success = await db.registerUserLocally(email.trim(), password, newUser);
    if (success) {
      _isLoggedIn = true;
      _currentUser = newUser;
      await db.saveUser(_currentUser);
      notifyListeners();
      return null; // Success
    }
    return "Email is already registered"; // Error message
  }

  /// Handles Google sign-in action (Mock)
  Future<void> loginWithGoogle() async {
    _isLoggedIn = true;
    _currentUser = const AppUser(
      id: 'u_google',
      name: 'Google User',
      email: 'google@example.com',
      avatarUrl: 'https://i.pravatar.cc/300?img=11',
      city: 'Islamabad',
      ratingAvg: 5.0,
      swapCount: 0,
      listingCount: 0,
    );
    final db = await DatabaseService.instance;
    await db.saveUser(_currentUser);
    notifyListeners();
  }

  /// Handles user logout action
  Future<void> logout() async {
    _isLoggedIn = false;
    final db = await DatabaseService.instance;
    await db.removeUser();
    notifyListeners();
  }

  /// Updates current user profile details (Name and City location) & saves to database
  Future<void> updateProfile({String? name, String? city}) async {
    _currentUser = _currentUser.copyWith(
      name: name ?? _currentUser.name,
      city: city ?? _currentUser.city,
    );
    notifyListeners();
    final db = await DatabaseService.instance;
    await db.saveUser(_currentUser);
  }
}
