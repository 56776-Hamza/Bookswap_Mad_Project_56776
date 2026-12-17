import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../models/app_user.dart';
import '../../models/book.dart';
import '../../models/swap_request.dart';
import '../../models/chat_message.dart';
import '../../models/app_notification.dart';

/// ---------------------------------------------------------------------------
/// AppDatabaseHelper: Fully Functional Embedded Relational SQLite Database
/// Supports Windows Desktop, Android, iOS, and Web platforms using sqflite & FFI.
/// Manages SQLite tables: users, books, wishlist, notifications, swap_requests, chat_messages.
/// ---------------------------------------------------------------------------
class AppDatabaseHelper {
  static const String dbName = 'bookswap.db';
  static const int dbVersion = 1;

  static Database? _database;
  static bool _isFfiInitialized = false;

  /// Private constructor
  AppDatabaseHelper._();
  static final AppDatabaseHelper instance = AppDatabaseHelper._();

  /// Returns active SQLite Database connection, initializing if necessary
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  /// Initializes SQLite database engine with platform FFI setup for desktop
  Future<Database> _initDatabase() async {
    try {
      if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        if (!_isFfiInitialized) {
          sqfliteFfiInit();
          databaseFactory = databaseFactoryFfi;
          _isFfiInitialized = true;
        }
      }

      final dbPath = await getDatabasesPath();
      final path = join(dbPath, dbName);

      debugPrint('Initializing SQLite Background Database at: $path');

      return await openDatabase(
        path,
        version: dbVersion,
        onCreate: _onCreateTables,
        onUpgrade: _onUpgradeTables,
      );
    } catch (e) {
      debugPrint('SQLite database initialization fallback: $e');
      rethrow;
    }
  }

  /// Creates relational SQLite database tables
  Future<void> _onCreateTables(Database db, int version) async {
    // 1. Users Table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        city TEXT NOT NULL,
        avatarUrl TEXT,
        ratingAvg REAL DEFAULT 5.0,
        swapCount INTEGER DEFAULT 0,
        listingCount INTEGER DEFAULT 0
      )
    ''');

    // 2. Books Table
    await db.execute('''
      CREATE TABLE books (
        id TEXT PRIMARY KEY,
        ownerId TEXT NOT NULL,
        ownerName TEXT NOT NULL,
        ownerAvatar TEXT,
        ownerCity TEXT NOT NULL,
        ownerRating REAL,
        ownerSwaps INTEGER,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        category TEXT NOT NULL,
        condition TEXT NOT NULL,
        description TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        status TEXT NOT NULL,
        distance TEXT
      )
    ''');

    // 3. Wishlist Table
    await db.execute('''
      CREATE TABLE wishlist (
        userId TEXT NOT NULL,
        bookId TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        PRIMARY KEY (userId, bookId)
      )
    ''');

    // 4. Notifications Table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        timeAgo TEXT,
        iconCodePoint INTEGER,
        createdAt TEXT NOT NULL,
        isRead INTEGER DEFAULT 0
      )
    ''');

    // 5. Swap Requests Table
    await db.execute('''
      CREATE TABLE swap_requests (
        id TEXT PRIMARY KEY,
        targetBookId TEXT NOT NULL,
        targetBookTitle TEXT NOT NULL,
        targetBookAuthor TEXT NOT NULL,
        targetBookCover TEXT NOT NULL,
        targetOwnerId TEXT NOT NULL,
        targetOwnerName TEXT NOT NULL,
        requesterId TEXT NOT NULL,
        requesterName TEXT NOT NULL,
        requesterAvatar TEXT,
        offeredBookId TEXT NOT NULL,
        offeredBookTitle TEXT NOT NULL,
        offeredBookAuthor TEXT NOT NULL,
        offeredBookCover TEXT NOT NULL,
        status TEXT NOT NULL,
        message TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    // 6. Chat Messages Table
    await db.execute('''
      CREATE TABLE chat_messages (
        id TEXT PRIMARY KEY,
        requestId TEXT NOT NULL,
        senderId TEXT NOT NULL,
        senderName TEXT NOT NULL,
        text TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        isMe INTEGER DEFAULT 1
      )
    ''');

    debugPrint('All SQLite Database Tables created successfully!');
  }

  Future<void> _onUpgradeTables(Database db, int oldVersion, int newVersion) async {
    // Database schema migrations
  }

  // ---------------------------------------------------------------------------
  // USERS CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  Future<void> insertUser(AppUser user, String password) async {
    final db = await database;
    await db.insert(
      'users',
      {
        'id': user.id,
        'name': user.name,
        'email': user.email.toLowerCase(),
        'password': password,
        'city': user.city,
        'avatarUrl': user.avatarUrl,
        'ratingAvg': user.ratingAvg,
        'swapCount': user.swapCount,
        'listingCount': user.listingCount,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<AppUser?> loginUser(String email, String password) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'LOWER(email) = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
    );
    if (res.isNotEmpty) {
      return AppUser.fromJson(res.first);
    }
    return null;
  }

  Future<List<AppUser>> getAllUsers() async {
    final db = await database;
    final res = await db.query('users');
    return res.map((map) => AppUser.fromJson(map)).toList();
  }

  // ---------------------------------------------------------------------------
  // BOOKS CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  Future<void> saveBooks(List<Book> books) async {
    final db = await database;
    final batch = db.batch();
    for (var b in books) {
      batch.insert(
        'books',
        {
          'id': b.id,
          'ownerId': b.ownerId,
          'ownerName': b.ownerName,
          'ownerAvatar': b.ownerAvatar,
          'ownerCity': b.ownerCity,
          'ownerRating': b.ownerRating,
          'ownerSwaps': b.ownerSwaps,
          'title': b.title,
          'author': b.author,
          'category': b.category,
          'condition': b.condition.displayName,
          'description': b.description,
          'imageUrl': b.imageUrl,
          'status': b.status,
          'distance': b.distance,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Book>> getAllBooks() async {
    final db = await database;
    final res = await db.query('books');
    return res.map((map) => Book.fromJson(map)).toList();
  }

  // ---------------------------------------------------------------------------
  // WISHLIST CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  Future<Set<String>> getWishlist(String userId) async {
    final db = await database;
    final res = await db.query(
      'wishlist',
      columns: ['bookId'],
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return res.map((map) => map['bookId'] as String).toSet();
  }

  Future<void> saveWishlist(String userId, Set<String> bookIds) async {
    final db = await database;
    await db.delete('wishlist', where: 'userId = ?', whereArgs: [userId]);
    final batch = db.batch();
    for (var bId in bookIds) {
      batch.insert('wishlist', {
        'userId': userId,
        'bookId': bId,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // NOTIFICATIONS CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  Future<List<AppNotification>> getNotifications(String userId) async {
    final db = await database;
    final res = await db.query(
      'notifications',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return res.map((map) => AppNotification.fromJson(map)).toList();
  }

  Future<void> insertNotification(AppNotification notification) async {
    final db = await database;
    await db.insert(
      'notifications',
      notification.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // SWAP REQUESTS CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  Future<List<SwapRequest>> getSwapRequests() async {
    final db = await database;
    final res = await db.query('swap_requests', orderBy: 'createdAt DESC');
    return res.map((map) => SwapRequest.fromJson(map)).toList();
  }

  Future<void> saveSwapRequests(List<SwapRequest> requests) async {
    final db = await database;
    final batch = db.batch();
    for (var r in requests) {
      batch.insert('swap_requests', r.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // CHAT MESSAGES CRUD OPERATIONS
  // ---------------------------------------------------------------------------

  Future<List<ChatMessage>> getChatMessages(String requestId) async {
    final db = await database;
    final res = await db.query(
      'chat_messages',
      where: 'requestId = ?',
      whereArgs: [requestId],
      orderBy: 'timestamp ASC',
    );
    return res.map((map) => ChatMessage.fromJson(map)).toList();
  }

  Future<void> saveChatMessages(String requestId, List<ChatMessage> messages) async {
    final db = await database;
    final batch = db.batch();
    for (var m in messages) {
      batch.insert('chat_messages', m.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // DATABASE HEALTH & MONITORING STATS API
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> getDatabaseDiagnostics() async {
    final db = await database;
    final usersCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM users')) ?? 0;
    final booksCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM books')) ?? 0;
    final swapCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM swap_requests')) ?? 0;
    final chatCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM chat_messages')) ?? 0;

    return {
      'engine': 'SQLite FFI Embedded Database',
      'status': 'ACTIVE & RUNNING',
      'version': dbVersion,
      'usersCount': usersCount,
      'booksCount': booksCount,
      'swapCount': swapCount,
      'chatCount': chatCount,
      'lastSync': DateTime.now().toIso8601String(),
    };
  }
}
