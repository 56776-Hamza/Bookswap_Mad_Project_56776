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

  bool _isLoggedIn = true;

  AuthProvider() {
    _loadUserFromDatabase();
  }

  /// Load persisted user profile from DatabaseService
  Future<void> _loadUserFromDatabase() async {
    final db = await DatabaseService.instance;
    _currentUser = await db.getUser();
    notifyListeners();
  }

  AppUser get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  /// Handles standard email/password login action
  Future<void> login(String email, String password) async {
    _isLoggedIn = true;
    _currentUser = AppUser(
      id: 'u_xyz',
      name: email.contains('@') ? email.split('@')[0] : 'XYZ',
      email: email,
      avatarUrl: 'https://i.pravatar.cc/300?img=11',
      city: 'Islamabad',
      ratingAvg: 4.8,
      swapCount: 25,
      listingCount: 12,
    );
    notifyListeners();
    final db = await DatabaseService.instance;
    await db.saveUser(_currentUser);
  }

  /// Handles Google sign-in action
  Future<void> loginWithGoogle() async {
    _isLoggedIn = true;
    _currentUser = const AppUser(
      id: 'u_xyz',
      name: 'XYZ',
      email: 'xyz@example.com',
      avatarUrl: 'https://i.pravatar.cc/300?img=11',
      city: 'Islamabad',
      ratingAvg: 4.8,
      swapCount: 25,
      listingCount: 12,
    );
    notifyListeners();
    final db = await DatabaseService.instance;
    await db.saveUser(_currentUser);
  }

  /// Handles user logout action
  void logout() {
    _isLoggedIn = false;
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
