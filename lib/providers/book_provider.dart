import 'package:flutter/material.dart';
import '../models/book.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// BookProvider: Manages book inventory, search/category filtering, dynamic user binding,
/// and user-specific wishlist state fully integrated with DatabaseService.
/// ---------------------------------------------------------------------------
class BookProvider extends ChangeNotifier {
  String _selectedCategory = 'All';
  String _selectedCondition = 'All';
  String _searchQuery = '';
  String _currentUserId = 'u_xyz';
  bool _isLoading = true;

  List<Book> _books = [];
  Set<String> _userWishlistIds = {};

  BookProvider() {
    _loadBooksFromDatabase();
  }

  bool get isLoading => _isLoading;
  String get currentUserId => _currentUserId;

  /// Updates active user ID for dynamic filtering and wishlist loading
  Future<void> setCurrentUserId(String userId) async {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      final db = await DatabaseService.instance;
      _userWishlistIds = await db.getWishlistForUser(userId);
      notifyListeners();
    }
  }

  /// Loads books and active user wishlist from DatabaseService
  Future<void> _loadBooksFromDatabase() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseService.instance;
    _books = await db.getBooks();
    _userWishlistIds = await db.getWishlistForUser(_currentUserId);
    _isLoading = false;
    notifyListeners();
  }

  // Getters for state variables
  String get selectedCategory => _selectedCategory;
  String get selectedCondition => _selectedCondition;
  String get searchQuery => _searchQuery;
  List<Book> get allBooks => _books;

  /// Returns filtered books based on active category, search query, and condition filters
  List<Book> get filteredBooks {
    return _books.where((book) {
      final matchesCategory = _selectedCategory == 'All' || book.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.author.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          book.category.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCondition = _selectedCondition == 'All' ||
          book.condition.displayName == _selectedCondition;
      return matchesCategory && matchesSearch && matchesCondition;
    }).map((b) => b.copyWith(isWishlisted: _userWishlistIds.contains(b.id))).toList();
  }

  /// Recommended books section dynamically excluding current user's listings
  List<Book> getRecommendedBooks([String? userId]) {
    final activeId = userId ?? _currentUserId;
    return _books
        .where((b) => b.ownerId != activeId)
        .map((b) => b.copyWith(isWishlisted: _userWishlistIds.contains(b.id)))
        .take(8)
        .toList();
  }

  List<Book> get recommendedBooks => getRecommendedBooks();

  /// Nearby books section dynamically excluding current user's listings
  List<Book> getNearbyBooks([String? userId]) {
    final activeId = userId ?? _currentUserId;
    return _books
        .where((b) => b.ownerId != activeId)
        .map((b) => b.copyWith(isWishlisted: _userWishlistIds.contains(b.id)))
        .skip(1)
        .toList();
  }

  List<Book> get nearbyBooks => getNearbyBooks();

  /// User's own books listed for swap dynamically based on active user ID
  List<Book> getMyBooks([String? userId]) {
    final activeId = userId ?? _currentUserId;
    return _books
        .where((b) => b.ownerId == activeId)
        .map((b) => b.copyWith(isWishlisted: _userWishlistIds.contains(b.id)))
        .toList();
  }

  List<Book> get myBooks => getMyBooks();

  /// Available books belonging to the active user
  List<Book> getMyAvailableBooks([String? userId]) {
    final activeId = userId ?? _currentUserId;
    return _books
        .where((b) => b.ownerId == activeId && b.status == 'Available')
        .map((b) => b.copyWith(isWishlisted: _userWishlistIds.contains(b.id)))
        .toList();
  }

  List<Book> get myAvailableBooks => getMyAvailableBooks();

  /// Saved wishlist books list for active user
  List<Book> getWishlistBooks([String? userId]) {
    return _books
        .where((b) => _userWishlistIds.contains(b.id))
        .map((b) => b.copyWith(isWishlisted: true))
        .toList();
  }

  List<Book> get wishlistBooks => getWishlistBooks();

  /// Returns a specific book by ID
  Book? getBookById(String id) {
    try {
      final b = _books.firstWhere((b) => b.id == id);
      return b.copyWith(isWishlisted: _userWishlistIds.contains(b.id));
    } catch (_) {
      return null;
    }
  }

  /// Filter setters
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setCondition(String condition) {
    _selectedCondition = condition;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Toggles wishlist status for a specific book per active user & persists to DatabaseService
  Future<void> toggleWishlist(String bookId, [String? userId]) async {
    final activeId = userId ?? _currentUserId;

    if (_userWishlistIds.contains(bookId)) {
      _userWishlistIds.remove(bookId);
    } else {
      _userWishlistIds.add(bookId);
    }
    notifyListeners();

    final db = await DatabaseService.instance;
    await db.saveWishlistForUser(activeId, _userWishlistIds);
  }

  /// Adds a new book listing to the inventory & persists to DatabaseService
  Future<void> addBook(Book newBook) async {
    _books.insert(0, newBook);
    notifyListeners();
    final db = await DatabaseService.instance;
    await db.saveBooks(_books);
  }

  /// Updates status of a book listing (e.g. Available ➔ Swapped) & persists to DatabaseService
  Future<void> updateBookStatus(String bookId, String newStatus) async {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1) {
      _books[index] = _books[index].copyWith(status: newStatus);
      notifyListeners();
      final db = await DatabaseService.instance;
      await db.saveBooks(_books);
    }
  }
}
