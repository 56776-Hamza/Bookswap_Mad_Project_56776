import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/app_user.dart';
import '../../models/book.dart';
import '../../models/swap_request.dart';
import '../../models/chat_message.dart';
import '../database/database_service.dart';

/// ---------------------------------------------------------------------------
/// SupabaseService: Central Cloud Backend Integration Layer
/// Manages real-time Supabase authentication, database queries, and live subscriptions
/// for users, books, swap requests, chat messages, wishlists, and notifications.
/// Features automatic fallback to local SQLite database when offline or unconfigured.
/// ---------------------------------------------------------------------------
class SupabaseService {
  // Configurable Supabase environment parameters
  static const String supabaseUrl = 'https://your-project.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlvdXItcHJvamVjdCIsInJvbGUiOiJhbm9uIiwiaWF0IjoxNzA0MDY3MjAwLCJleHAiOjIwMTk2NDMyMDB9.sampleKey';

  static bool _isInitialized = false;
  static SupabaseClient? _client;

  static SupabaseClient? get client => _client;
  static bool get isInitialized => _isInitialized && _client != null;

  /// Initializes Supabase SDK
  static Future<void> initialize() async {
    try {
      if (supabaseUrl.contains('your-project')) {
        debugPrint('Supabase using mock/local fallback until credentials configured.');
        return;
      }
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      _client = Supabase.instance.client;
      _isInitialized = true;
      debugPrint('Supabase backend initialized successfully!');
    } catch (e) {
      debugPrint('Supabase initialization warning: $e');
      _isInitialized = false;
    }
  }

  // ---------------------------------------------------------------------------
  // AUTHENTICATION
  // ---------------------------------------------------------------------------

  /// Sign up user with email & password in Supabase
  static Future<AppUser?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String city,
    String? avatarUrl,
  }) async {
    if (!isInitialized) {
      final db = await DatabaseService.instance;
      final newUser = AppUser(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        name: fullName,
        email: email,
        avatarUrl: avatarUrl ?? '',
        city: city,
        ratingAvg: 5.0,
        swapCount: 0,
        listingCount: 0,
      );
      await db.registerUserLocally(email, password, newUser);
      return newUser;
    }

    try {
      final authResponse = await client!.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName,
          'city': city,
          'avatar_url': avatarUrl ?? '',
        },
      );

      final user = authResponse.user;
      if (user != null) {
        final profile = AppUser(
          id: user.id,
          name: fullName,
          email: email,
          avatarUrl: avatarUrl ?? '',
          city: city,
          ratingAvg: 5.0,
          swapCount: 0,
          listingCount: 0,
        );

        await client!.from('profiles').upsert(profile.toJson());
        return profile;
      }
    } catch (e) {
      debugPrint('Supabase sign up error: $e');
    }
    return null;
  }

  /// Sign in user with email & password
  static Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    if (!isInitialized) {
      final db = await DatabaseService.instance;
      return await db.loginUserLocally(email, password);
    }

    try {
      final authResponse = await client!.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final user = authResponse.user;
      if (user != null) {
        final response = await client!.from('profiles').select().eq('id', user.id).single();
        return AppUser.fromJson(response);
      }
    } catch (e) {
      debugPrint('Supabase sign in error: $e');
    }
    return null;
  }

  /// Sign out current user
  static Future<void> signOut() async {
    if (isInitialized) {
      await client!.auth.signOut();
    }
  }

  // ---------------------------------------------------------------------------
  // LIVE BOOKS QUERY & DATABASE SYNC
  // ---------------------------------------------------------------------------

  /// Fetches all active books from Supabase backend
  static Future<List<Book>> fetchBooks() async {
    if (!isInitialized) {
      final db = await DatabaseService.instance;
      return await db.getBooks();
    }

    try {
      final response = await client!.from('books').select().order('created_at', ascending: false);
      final List<dynamic> data = response;
      return data.map((json) => Book.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Supabase fetchBooks error: $e');
      final db = await DatabaseService.instance;
      return await db.getBooks();
    }
  }

  /// Uploads/Inserts a new book to Supabase backend
  static Future<bool> insertBook(Book book) async {
    if (!isInitialized) {
      final db = await DatabaseService.instance;
      final current = await db.getBooks();
      current.insert(0, book);
      await db.saveBooks(current);
      return true;
    }

    try {
      await client!.from('books').insert(book.toJson());
      return true;
    } catch (e) {
      debugPrint('Supabase insertBook error: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // SWAP REQUESTS QUERY & DATABASE SYNC
  // ---------------------------------------------------------------------------

  /// Fetches all swap requests from Supabase backend
  static Future<List<SwapRequest>> fetchSwapRequests() async {
    if (!isInitialized) {
      final db = await DatabaseService.instance;
      return await db.getSwapRequests();
    }

    try {
      final response = await client!.from('swap_requests').select().order('created_at', ascending: false);
      final List<dynamic> data = response;
      return data.map((json) => SwapRequest.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Supabase fetchSwapRequests error: $e');
      final db = await DatabaseService.instance;
      return await db.getSwapRequests();
    }
  }

  /// Creates a new swap request proposal in Supabase
  static Future<bool> createSwapRequest(SwapRequest request) async {
    if (!isInitialized) {
      final db = await DatabaseService.instance;
      final current = await db.getSwapRequests();
      current.insert(0, request);
      await db.saveSwapRequests(current);
      return true;
    }

    try {
      await client!.from('swap_requests').insert(request.toJson());
      return true;
    } catch (e) {
      debugPrint('Supabase createSwapRequest error: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // CHAT MESSAGES QUERY & DATABASE SYNC
  // ---------------------------------------------------------------------------

  /// Fetches real-time chat messages for a specific request ID
  static Future<List<ChatMessage>> fetchChatMessages(String requestId) async {
    if (!isInitialized) {
      final db = await DatabaseService.instance;
      return await db.getChatMessages(requestId);
    }

    try {
      final response = await client!
          .from('chat_messages')
          .select()
          .eq('request_id', requestId)
          .order('timestamp', ascending: true);
      final List<dynamic> data = response;
      return data.map((json) => ChatMessage.fromJson(json)).toList();
    } catch (e) {
      debugPrint('Supabase fetchChatMessages error: $e');
      final db = await DatabaseService.instance;
      return await db.getChatMessages(requestId);
    }
  }

  /// Sends a chat message to Supabase backend
  static Future<bool> sendChatMessage(ChatMessage message) async {
    if (!isInitialized) {
      final db = await DatabaseService.instance;
      final current = await db.getChatMessages(message.requestId);
      current.add(message);
      await db.saveChatMessages(message.requestId, current);
      return true;
    }

    try {
      await client!.from('chat_messages').insert(message.toJson());
      return true;
    } catch (e) {
      debugPrint('Supabase sendChatMessage error: $e');
      return false;
    }
  }
}
