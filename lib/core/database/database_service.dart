import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/book.dart';
import '../../models/swap_request.dart';
import '../../models/chat_message.dart';
import '../../models/app_user.dart';
import '../../models/app_notification.dart';

/// ---------------------------------------------------------------------------
/// DatabaseService: Local Data Persistence Manager
/// Uses SharedPreferences as a cross-platform JSON-key/value database
/// supporting Web (Chrome), Windows Desktop, Android, and iOS.
/// Stores registered users, book ownership, per-user wishlists, dynamic notifications,
/// swap requests, and chat logs cleanly.
/// ---------------------------------------------------------------------------
class DatabaseService {
  static const String _keyBooks = 'db_books';
  static const String _keyWishlistPrefix = 'db_wishlist_';
  static const String _keyNotificationsPrefix = 'db_notifications_';
  static const String _keySwapRequests = 'db_swap_requests';
  static const String _keyChatMessages = 'db_chat_messages';
  static const String _keyUser = 'db_user';
  static const String _keyAllUsersMap = 'db_all_users_map';
  static const String _keyThemeMode = 'db_theme_dark';
  static const String _keyDbVersion = 'db_version';
  
  static const String _currentDbVersion = 'v3_dynamic_users_wishlist_notifications';

  static DatabaseService? _instance;
  static SharedPreferences? _prefs;

  DatabaseService._();

  /// Singleton Instance Accessor
  static Future<DatabaseService> get instance async {
    _instance ??= DatabaseService._();
    _prefs ??= await SharedPreferences.getInstance();
    await _instance!._seedInitialUsersIfEmpty();
    return _instance!;
  }

  /// Seeds default system users if the database is newly initialized
  Future<void> _seedInitialUsersIfEmpty() async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);
    if (authMap.isEmpty) {
      final defaultUsers = [
        const AppUser(
          id: 'u_xyz',
          name: 'XYZ',
          email: 'xyz@example.com',
          avatarUrl: '',
          city: 'Islamabad',
          ratingAvg: 4.9,
          swapCount: 25,
          listingCount: 4,
        ),
        const AppUser(
          id: 'u_ayesha',
          name: 'Ayesha Khan',
          email: 'ayesha@example.com',
          avatarUrl: '',
          city: 'Islamabad',
          ratingAvg: 4.8,
          swapCount: 12,
          listingCount: 3,
        ),
        const AppUser(
          id: 'u_hassan',
          name: 'Hassan Malik',
          email: 'hassan@example.com',
          avatarUrl: '',
          city: 'Islamabad',
          ratingAvg: 4.6,
          swapCount: 6,
          listingCount: 2,
        ),
        const AppUser(
          id: 'u_ali',
          name: 'Ali Raza',
          email: 'ali@example.com',
          avatarUrl: '',
          city: 'Lahore',
          ratingAvg: 4.9,
          swapCount: 15,
          listingCount: 5,
        ),
        const AppUser(
          id: 'u_zainab',
          name: 'Zainab Ahmed',
          email: 'zainab@example.com',
          avatarUrl: '',
          city: 'Islamabad',
          ratingAvg: 4.9,
          swapCount: 18,
          listingCount: 4,
        ),
      ];

      for (var u in defaultUsers) {
        authMap[u.email] = {
          'password': 'password123',
          'user': u.toJson(),
        };
      }
      await _prefs?.setString(_keyAllUsersMap, jsonEncode(authMap));
    }
  }

  // ---------------------------------------------------------------------------
  // 1. BOOKS DATABASE OPERATIONS (50+ Diverse Book Catalog)
  // ---------------------------------------------------------------------------

  /// Returns initial catalog of high-quality books
  static List<Book> getInitialMockBooks() {
    return [
      Book(
        id: 'b1',
        ownerId: 'u_ayesha',
        ownerName: 'Ayesha Khan',
        ownerAvatar: '',
        ownerCity: 'Islamabad',
        ownerRating: 4.8,
        ownerSwaps: 12,
        title: 'Atomic Habits',
        author: 'James Clear',
        category: 'Self Help',
        condition: BookCondition.likeNew,
        description: 'An easy & proven way to build good habits & break bad ones. Read once, excellent condition.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg',
        status: 'Available',
        distance: '2.5 km away',
      ),
      Book(
        id: 'b2',
        ownerId: 'u_hassan',
        ownerName: 'Hassan Malik',
        ownerAvatar: '',
        ownerCity: 'Islamabad',
        ownerRating: 4.6,
        ownerSwaps: 6,
        title: 'Thinking, Fast and Slow',
        author: 'Daniel Kahneman',
        category: 'Self Help',
        condition: BookCondition.good,
        description: 'Explores system 1 and system 2 thinking patterns. Minor highlighting on chapter 3.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780374533557-L.jpg',
        status: 'Available',
        distance: '4.0 km away',
      ),
      Book(
        id: 'b3',
        ownerId: 'u_xyz',
        ownerName: 'XYZ',
        ownerAvatar: '',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 25,
        title: 'Deep Work',
        author: 'Cal Newport',
        category: 'Self Help',
        condition: BookCondition.good,
        description: 'Rules for focused success in a distracted world. Clean copy.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9781455586691-L.jpg',
        status: 'Available',
        distance: '0 km away',
      ),
      Book(
        id: 'b4',
        ownerId: 'u_zainab',
        ownerName: 'Zainab Ahmed',
        ownerAvatar: '',
        ownerCity: 'Islamabad',
        ownerRating: 4.9,
        ownerSwaps: 18,
        title: 'The Psychology of Money',
        author: 'Morgan Housel',
        category: 'Self Help',
        condition: BookCondition.likeNew,
        description: 'Timeless lessons on wealth, greed, and financial happiness.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780857197689-L.jpg',
        status: 'Available',
        distance: '1.2 km away',
      ),
      Book(
        id: 'b10',
        ownerId: 'u_ayesha',
        ownerName: 'Ayesha Khan',
        ownerAvatar: '',
        ownerCity: 'Islamabad',
        ownerRating: 4.7,
        ownerSwaps: 6,
        title: 'To Kill a Mockingbird',
        author: 'Harper Lee',
        category: 'Fiction',
        condition: BookCondition.likeNew,
        description: 'Pulitzer Prize-winning masterpiece of modern American literature.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780060935467-L.jpg',
        status: 'Available',
        distance: '1.8 km away',
      ),
      Book(
        id: 'b11',
        ownerId: 'u_ali',
        ownerName: 'Ali Raza',
        ownerAvatar: '',
        ownerCity: 'Lahore',
        ownerRating: 4.9,
        ownerSwaps: 14,
        title: 'The Great Gatsby',
        author: 'F. Scott Fitzgerald',
        category: 'Fiction',
        condition: BookCondition.newBook,
        description: 'Tragic novel about Jay Gatsby and the American dream in the 1920s.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780743273565-L.jpg',
        status: 'Available',
        distance: '8.0 km away',
      ),
      Book(
        id: 'b16',
        ownerId: 'u_xyz',
        ownerName: 'XYZ',
        ownerAvatar: '',
        ownerCity: 'Islamabad',
        ownerRating: 5.0,
        ownerSwaps: 15,
        title: 'Clean Code',
        author: 'Robert C. Martin',
        category: 'Programming',
        condition: BookCondition.newBook,
        description: 'A handbook of agile software craftsmanship. Brand new condition, unread copy.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg',
        status: 'Available',
        distance: '0 km away',
      ),
      Book(
        id: 'b26',
        ownerId: 'u_ali',
        ownerName: 'Ali Raza',
        ownerAvatar: '',
        ownerCity: 'Lahore',
        ownerRating: 4.8,
        ownerSwaps: 12,
        title: 'The Lean Startup',
        author: 'Eric Ries',
        category: 'Business',
        condition: BookCondition.likeNew,
        description: 'How today\'s entrepreneurs use continuous innovation to create radically successful businesses.',
        imageUrl: 'https://covers.openlibrary.org/b/isbn/9780307887894-L.jpg',
        status: 'Available',
        distance: '3.5 km away',
      ),
    ];
  }

  /// Fetch all books from local database
  Future<List<Book>> getBooks() async {
    final dbVersion = _prefs?.getString(_keyDbVersion);
    if (dbVersion != _currentDbVersion) {
      await _prefs?.remove(_keyBooks);
      await _prefs?.remove(_keySwapRequests);
      await _prefs?.setString(_keyDbVersion, _currentDbVersion);
    }

    final jsonString = _prefs?.getString(_keyBooks);

    if (jsonString == null || jsonString.isEmpty) {
      final defaultBooks = getInitialMockBooks();
      await saveBooks(defaultBooks);
      return defaultBooks;
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => Book.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return getInitialMockBooks();
    }
  }

  /// Persist books list into database
  Future<void> saveBooks(List<Book> books) async {
    final jsonList = books.map((b) => b.toJson()).toList();
    await _prefs?.setString(_keyBooks, jsonEncode(jsonList));
  }

  // ---------------------------------------------------------------------------
  // 2. WISHLIST DATABASE OPERATIONS (PER USER)
  // ---------------------------------------------------------------------------

  /// Fetch list of wishlisted book IDs for a specific user
  Future<Set<String>> getWishlistForUser(String userId) async {
    final List<String>? list = _prefs?.getStringList('$_keyWishlistPrefix$userId');
    return list?.toSet() ?? {};
  }

  /// Save wishlisted book IDs set for a specific user
  Future<void> saveWishlistForUser(String userId, Set<String> ids) async {
    await _prefs?.setStringList('$_keyWishlistPrefix$userId', ids.toList());
  }

  // ---------------------------------------------------------------------------
  // 3. NOTIFICATIONS DATABASE OPERATIONS (PER USER)
  // ---------------------------------------------------------------------------

  /// Initial mock notifications for demo users
  static List<AppNotification> getInitialMockNotifications(String userId) {
    return [
      AppNotification(
        id: 'n1',
        userId: userId,
        title: 'Welcome to BookSwap!',
        body: 'Start exploring books nearby or list your first book for swapping.',
        timeAgo: '1 hour ago',
        iconData: Icons.menu_book_rounded,
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ];
  }

  /// Fetch all notifications for a specific user
  Future<List<AppNotification>> getNotificationsForUser(String userId) async {
    final jsonString = _prefs?.getString('$_keyNotificationsPrefix$userId');
    if (jsonString == null || jsonString.isEmpty) {
      final defaults = getInitialMockNotifications(userId);
      await saveNotificationsForUser(userId, defaults);
      return defaults;
    }
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList.map((item) => AppNotification.fromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return getInitialMockNotifications(userId);
    }
  }

  /// Save notifications list for a specific user
  Future<void> saveNotificationsForUser(String userId, List<AppNotification> notifications) async {
    final jsonList = notifications.map((n) => n.toJson()).toList();
    await _prefs?.setString('$_keyNotificationsPrefix$userId', jsonEncode(jsonList));
  }

  /// Add a new notification for a specific user
  Future<void> addNotificationForUser(String userId, AppNotification notification) async {
    final current = await getNotificationsForUser(userId);
    current.insert(0, notification);
    await saveNotificationsForUser(userId, current);
  }

  // ---------------------------------------------------------------------------
  // 4. SWAP REQUESTS DATABASE OPERATIONS
  // ---------------------------------------------------------------------------

  /// Initial mock swap requests
  static List<SwapRequest> getInitialMockSwapRequests() {
    return [
      SwapRequest(
        id: 'req_1',
        targetBookId: 'b16',
        targetBookTitle: 'Clean Code',
        targetBookAuthor: 'Robert C. Martin',
        targetBookCover: 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg',
        targetOwnerId: 'u_xyz',
        targetOwnerName: 'XYZ',
        requesterId: 'u_ali',
        requesterName: 'Ali Raza',
        requesterAvatar: '',
        offeredBookId: 'b26',
        offeredBookTitle: 'The Lean Startup',
        offeredBookAuthor: 'Eric Ries',
        offeredBookCover: 'https://covers.openlibrary.org/b/isbn/9780307887894-L.jpg',
        status: 'Pending',
        message: 'Hi! I would love to trade my Lean Startup for your Clean Code book.',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      SwapRequest(
        id: 'req_4',
        targetBookId: 'b1',
        targetBookTitle: 'Atomic Habits',
        targetBookAuthor: 'James Clear',
        targetBookCover: 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg',
        targetOwnerId: 'u_ayesha',
        targetOwnerName: 'Ayesha Khan',
        requesterId: 'u_xyz',
        requesterName: 'XYZ',
        requesterAvatar: '',
        offeredBookId: 'b16',
        offeredBookTitle: 'Clean Code',
        offeredBookAuthor: 'Robert C. Martin',
        offeredBookCover: 'https://covers.openlibrary.org/b/isbn/9780132350884-L.jpg',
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
  // 5. CHAT MESSAGES DATABASE OPERATIONS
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
      } else if (requestId == 'req_1') {
        final mockMsgs = [
          ChatMessage(
            id: 'm101',
            requestId: 'req_1',
            senderId: 'u_ali',
            senderName: 'Ali Raza',
            text: "Hi! I would love to trade my Lean Startup for your Clean Code book.",
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
            isMe: false,
          ),
          ChatMessage(
            id: 'm102',
            requestId: 'req_1',
            senderId: 'u_xyz',
            senderName: 'XYZ',
            text: "Hey Ali! Lean Startup sounds great. Is your copy in good condition?",
            timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
            isMe: true,
          ),
          ChatMessage(
            id: 'm103',
            requestId: 'req_1',
            senderId: 'u_ali',
            senderName: 'Ali Raza',
            text: "Yes, it's like new! We can meet at the university library.",
            timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
            isMe: false,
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
  // 6. USER PROFILE, AUTH & THEME PERSISTENCE
  // ---------------------------------------------------------------------------

  /// Register a new user in the local database
  Future<bool> registerUserLocally(String email, String password, AppUser user) async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);

    final normalizedEmail = email.trim().toLowerCase();
    if (authMap.containsKey(normalizedEmail)) {
      return false; // Email already registered
    }

    authMap[normalizedEmail] = {
      'password': password,
      'user': user.toJson(),
    };

    await _prefs?.setString(_keyAllUsersMap, jsonEncode(authMap));
    return true;
  }

  /// Get total registered users count for Admin Panel
  Future<int> getTotalUsersCount() async {
    final users = await getAllRegisteredUsers();
    return users.length;
  }
  
  /// Get all registered users for Admin Panel
  Future<List<AppUser>> getAllRegisteredUsers() async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);
    List<AppUser> users = [];
    authMap.forEach((key, value) {
      if (value is Map && value.containsKey('user')) {
        users.add(AppUser.fromJson(value['user']));
      }
    });
    return users;
  }

  /// Verify credentials and return the matched user if valid
  Future<AppUser?> loginUserLocally(String email, String password) async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);

    final normalizedEmail = email.trim().toLowerCase();
    if (!authMap.containsKey(normalizedEmail)) return null;

    final data = authMap[normalizedEmail] as Map<String, dynamic>;
    if (data['password'] == password) {
      return AppUser.fromJson(data['user']);
    }

    return null; // Invalid password
  }

  /// Update an existing registered user profile in the database
  Future<void> updateRegisteredUser(AppUser updatedUser) async {
    final mapStr = _prefs?.getString(_keyAllUsersMap) ?? '{}';
    Map<String, dynamic> authMap = jsonDecode(mapStr);

    final normalizedEmail = updatedUser.email.trim().toLowerCase();
    if (authMap.containsKey(normalizedEmail)) {
      final currentObj = authMap[normalizedEmail] as Map<String, dynamic>;
      authMap[normalizedEmail] = {
        'password': currentObj['password'],
        'user': updatedUser.toJson(),
      };
      await _prefs?.setString(_keyAllUsersMap, jsonEncode(authMap));
    }
  }

  /// Fetch currently saved session user or return null if none logged in
  Future<AppUser?> getUser() async {
    final jsonString = _prefs?.getString(_keyUser);
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        return AppUser.fromJson(jsonDecode(jsonString));
      } catch (_) {}
    }
    return null; // No session active
  }

  /// Save currently logged-in user profile
  Future<void> saveUser(AppUser user) async {
    await _prefs?.setString(_keyUser, jsonEncode(user.toJson()));
    await updateRegisteredUser(user);
  }

  /// Remove currently logged-in user (logout)
  Future<void> removeUser() async {
    await _prefs?.remove(_keyUser);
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
