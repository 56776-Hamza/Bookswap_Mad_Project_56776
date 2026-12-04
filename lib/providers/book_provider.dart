import 'package:flutter/material.dart';
import '../models/book.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// BookProvider: Manages book inventory, search/category filtering, and wishlist
/// Fully integrated with DatabaseService for persistent local storage.
/// ---------------------------------------------------------------------------
class BookProvider extends ChangeNotifier {
  String _selectedCategory = 'All';
  String _selectedCondition = 'All';
  String _searchQuery = '';
  bool _isLoading = true;

  List<Book> _books = [];

  BookProvider() {
    _loadBooksFromDatabase();
  }

  bool get isLoading => _isLoading;

  /// Loads books and wishlist state from DatabaseService
  Future<void> _loadBooksFromDatabase() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseService.instance;
    _books = await db.getBooks();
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
    }).toList();
  }

  /// Recommended books section (takes top 8 books)
  List<Book> get recommendedBooks {
    return _books.where((b) => b.ownerId != 'u_xyz').take(8).toList();
  }

  /// Nearby books section
  List<Book> get nearbyBooks {
    return _books.where((b) => b.ownerId != 'u_xyz').skip(1).toList();
  }

  /// User's own books listed for swap
  List<Book> get myBooks {
    return _books.where((b) => b.ownerId == 'u_xyz').toList();
  }

  /// Available books belonging to the current user
  List<Book> get myAvailableBooks {
    return _books.where((b) => b.ownerId == 'u_xyz' && b.status == 'Available').toList();
  }

  /// Saved wishlist books list
  List<Book> get wishlistBooks {
    return _books.where((b) => b.isWishlisted).toList();
  }

  /// Returns a specific book by ID
  Book? getBookById(String id) {
    try {
      return _books.firstWhere((b) => b.id == id);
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

  /// Toggles wishlist heart status for a specific book & saves to DatabaseService
  Future<void> toggleWishlist(String bookId) async {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index != -1) {
      final updated = _books[index].copyWith(
        isWishlisted: !_books[index].isWishlisted,
      );
      _books[index] = updated;
      notifyListeners();

      final db = await DatabaseService.instance;
      final wishlistIds = _books.where((b) => b.isWishlisted).map((b) => b.id).toSet();
      await db.saveWishlistIds(wishlistIds);
      await db.saveBooks(_books);
    }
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
