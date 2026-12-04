import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/book.dart';
import '../../models/swap_request.dart';
import '../../models/chat_message.dart';
import '../../models/app_user.dart';

/// ---------------------------------------------------------------------------
/// DatabaseService: Local Data Persistence Manager
/// Uses SharedPreferences as a cross-platform JSON-key/value database
/// supporting Web (Chrome), Windows Desktop, Android, and iOS.
/// ---------------------------------------------------------------------------
class DatabaseService {
  static const String _keyBooks = 'db_books';
  static const String _keyWishlist = 'db_wishlist';
  static const String _keySwapRequests = 'db_swap_requests';
  static const String _keyChatMessages = 'db_chat_messages';
  static const String _keyUser = 'db_user';
  static const String _keyThemeMode = 'db_theme_dark';

  static DatabaseService? _instance;
  static SharedPreferences? _prefs;

  DatabaseService._();

  /// Singleton Instance Accessor
  static Future<DatabaseService> get instance async {
    _instance ??= DatabaseService._();
    _prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // ---------------------------------------------------------------------------
  // 1. BOOKS DATABASE OPERATIONS
  // ---------------------------------------------------------------------------

  /// Load initial mock books if database is empty
  static List<Book> getInitialMockBooks() {
    return [
      Book(
        id: 'b1',
        ownerId: 'u_ayesha',
        ownerName: 'Ayesha Khan',
        ownerAvatar: 'https://i.pravatar.cc/150?img=5',
        ownerCity: 'Islamabad',
        ownerRating: 4.8,
        ownerSwaps: 12,
        title: 'Atomic Habits',
        author: 'James Clear',
        category: 'Self Help',
        condition: BookCondition.likeNew,
        description: 'An easy & proven way to build good habits & break bad ones. Read once, excellent condition with minor pencil underlinings.',
        imageUrl: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&q=80&w=400',
        status: 'Available',
        distance: '2.5 km away',
      ),
      Book(
        id: 'b2',
        ownerId: 'u_ali',
        ownerName: 'Ali Raza',
        ownerAvatar: 'https://i.pravatar.cc/150?img=12',
        ownerCity: 'Rawalpindi',
        ownerRating: 4.9,
        ownerSwaps: 8,
        title: 'The Alchemist',
        author: 'Paulo Coelho',
        category: 'Fiction',
        condition: BookCondition.good,
        description: 'A magical story about following your dreams. Clean pages, slight spine wear.',
        imageUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&q=80&w=400',
        status: 'Available',
        distance: '4.1 km away',
      ),
      Book(
        id: 'b3',
        ownerId: 'u_xyz',
        ownerName: 'XYZ',
        ownerAvatar: 'https://i.pravatar.cc/300?img=11',
        ownerCity: 'Islamabad',
        ownerRating: 5.0,
        ownerSwaps: 15,
        title: 'Clean Code',
        author: 'Robert C. Martin',
        category: 'Programming',
        condition: BookCondition.newBook,
        description: 'A handbook of agile software craftsmanship. Brand new condition, unread copy.',
        imageUrl: 'https://images.unsplash.com/photo-1532012197267-da84d127e765?auto=format&fit=crop&q=80&w=400',
        status: 'Available',
        distance: '0 km away',
      ),
      Book(
        id: 'b4',
        ownerId: 'u_sara',
        ownerName: 'Sara Khan',
        ownerAvatar: 'https://i.pravatar.cc/150?img=9',
        ownerCity: 'Islamabad',
        ownerRating: 4.7,
        ownerSwaps: 6,
        title: 'Dune',
        author: 'Frank Herbert',
        category: 'Science Fiction',
        condition: BookCondition.good,
        description: 'Sci-fi classic novel. Great condition.',
        imageUrl: 'https://images.unsplash.com/photo-1543002588-bfa74002ed7e?auto=format&fit=crop&q=80&w=400',
        status: 'Available',
        distance: '1.8 km away',
      ),
    ];
  }

  /// Fetch all books from local database
  Future<List<Book>> getBooks() async {
    final jsonString = _prefs?.getString(_keyBooks);
    final wishlistedIds = await getWishlistIds();

    if (jsonString == null || jsonString.isEmpty) {
      final defaultBooks = getInitialMockBooks();
      await saveBooks(defaultBooks);
      return defaultBooks;
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) {
        final book = Book.fromJson(item as Map<String, dynamic>);
        return book.copyWith(isWishlisted: wishlistedIds.contains(book.id));
      }).toList();
    } catch (_) {
      return getInitialMockBooks();
    }
  }

  /// Persist books list into database
  Future<void> saveBooks(List<Book> books) async {
    final jsonList = books.map((b) => b.toJson()).toList();
    await _prefs?.setString(_keyBooks, jsonEncode(jsonList));
  }

  /// Save new book to database
  Future<void> insertBook(Book book) async {
    final books = await getBooks();
    books.insert(0, book);
    await saveBooks(books);
  }

  // ---------------------------------------------------------------------------
  // 2. WISHLIST DATABASE OPERATIONS
  // ---------------------------------------------------------------------------

  /// Fetch list of wishlisted book IDs
  Future<Set<String>> getWishlistIds() async {
    final List<String>? list = _prefs?.getStringList(_keyWishlist);
    return list?.toSet() ?? {};
  }

  /// Save wishlisted book IDs set
  Future<void> saveWishlistIds(Set<String> ids) async {
    await _prefs?.setStringList(_keyWishlist, ids.toList());
  }

  // ---------------------------------------------------------------------------
  // 3. SWAP REQUESTS DATABASE OPERATIONS
  // ---------------------------------------------------------------------------

  /// Initial mock swap requests
  static List<SwapRequest> getInitialMockSwapRequests() {
    return [
      SwapRequest(
        id: 'req_1',
        targetBookId: 'b3',
        targetBookTitle: 'Clean Code',
        targetBookAuthor: 'Robert C. Martin',
        targetBookCover: 'https://images.unsplash.com/photo-1532012197267-da84d127e765?auto=format&fit=crop&q=80&w=400',
        targetOwnerId: 'u_xyz',
        targetOwnerName: 'XYZ',
        requesterId: 'u_ali',
        requesterName: 'Ali Raza',
        requesterAvatar: 'https://i.pravatar.cc/150?img=12',
        offeredBookId: 'b_offered_1',
        offeredBookTitle: 'The Lean Startup',
        offeredBookAuthor: 'Eric Ries',
        offeredBookCover: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&q=80&w=400',
        status: 'Pending',
        message: 'Hi! I would love to trade my Lean Startup for your Clean Code book.',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      SwapRequest(
        id: 'req_4',
        targetBookId: 'b1',
        targetBookTitle: 'Atomic Habits',
        targetBookAuthor: 'James Clear',
        targetBookCover: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&q=80&w=400',
        targetOwnerId: 'u_ayesha',
        targetOwnerName: 'Ayesha Khan',
        requesterId: 'u_xyz',
        requesterName: 'XYZ',
        requesterAvatar: 'https://i.pravatar.cc/300?img=11',
        offeredBookId: 'b3',
        offeredBookTitle: 'Clean Code',
        offeredBookAuthor: 'Robert C. Martin',
        offeredBookCover: 'https://images.unsplash.com/photo-1532012197267-da84d127e765?auto=format&fit=crop&q=80&w=400',
        status: 'Accepted',
        message: 'Hi! I would like to swap this book with you. Let me know if you are interested.',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    ];
  }

  /// Fetch all swap requests from database
  Future<List<SwapRequest>> getSwapRequests() async {
    final jsonString = _prefs?.getString(_keySwapRequests);
    if (jsonString == null || jsonString.isEmpty) {
      final defaultRequests = getInitialMockSwapRequests();
      await saveSwapRequests(defaultRequests);
      return defaultRequests;
    }
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => SwapRequest.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return getInitialMockSwapRequests();
    }
  }

  /// Persist swap requests into database
  Future<void> saveSwapRequests(List<SwapRequest> requests) async {
    final jsonList = requests.map((r) => r.toJson()).toList();
    await _prefs?.setString(_keySwapRequests, jsonEncode(jsonList));
  }

  // ---------------------------------------------------------------------------
  // 4. CHAT MESSAGES DATABASE OPERATIONS
  // ---------------------------------------------------------------------------

  /// Fetch messages for a specific swap request ID
  Future<List<ChatMessage>> getChatMessages(String requestId) async {
    final jsonString = _prefs?.getString('${_keyChatMessages}_$requestId');
    if (jsonString == null || jsonString.isEmpty) {
      if (requestId == 'req_4') {
        final mockMsgs = [
          ChatMessage(
            id: 'm1',
            requestId: 'req_4',
            senderId: 'u_ayesha',
            senderName: 'Ayesha Khan',
            text: "Hi! I'm interested in your Atomic Habits book.",
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
            isMe: false,
          ),
          ChatMessage(
            id: 'm2',
            requestId: 'req_4',
            senderId: 'u_xyz',
            senderName: 'XYZ',
            text: "Sure! Which book would you like to offer?",
            timestamp: DateTime.now().subtract(const Duration(minutes: 28)),
            isMe: true,
          ),
        ];
        await saveChatMessages(requestId, mockMsgs);
        return mockMsgs;
      }
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => ChatMessage.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Save chat messages for a specific request ID
  Future<void> saveChatMessages(String requestId, List<ChatMessage> messages) async {
    final jsonList = messages.map((m) => m.toJson()).toList();
    await _prefs?.setString('${_keyChatMessages}_$requestId', jsonEncode(jsonList));
  }

  // ---------------------------------------------------------------------------
  // 5. USER PROFILE & THEME PERSISTENCE
  // ---------------------------------------------------------------------------

  /// Fetch stored AppUser or return default user
  Future<AppUser> getUser() async {
    final jsonString = _prefs?.getString(_keyUser);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        return AppUser.fromJson(jsonDecode(jsonString));
      } catch (_) {}
    }
    return const AppUser(
      id: 'u_xyz',
      name: 'XYZ',
      email: 'xyz@example.com',
      avatarUrl: 'https://i.pravatar.cc/300?img=11',
      city: 'Islamabad',
      ratingAvg: 4.9,
      swapCount: 15,
      listingCount: 4,
    );
  }

  /// Save user profile
  Future<void> saveUser(AppUser user) async {
    await _prefs?.setString(_keyUser, jsonEncode(user.toJson()));
  }

  /// Save Theme Mode (true = Dark, false = Light)
  Future<void> saveThemeMode(bool isDark) async {
    await _prefs?.setBool(_keyThemeMode, isDark);
  }

  /// Get Theme Mode preference
  Future<bool?> getThemeMode() async {
    return _prefs?.getBool(_keyThemeMode);
  }
}
