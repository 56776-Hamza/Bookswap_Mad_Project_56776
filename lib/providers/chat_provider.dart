import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/app_user.dart';
import '../models/swap_request.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// ChatProvider: Real-Time Chat & Automated Counterparty Response Engine
/// Manages in-app message streams, dynamic user ownership, typing indicators,
/// background response simulation, and persistent chat history.
/// ---------------------------------------------------------------------------
class ChatProvider extends ChangeNotifier {
  final Map<String, List<ChatMessage>> _messages = {};
  final Map<String, bool> _typingStates = {};
  final Map<String, StreamController<List<ChatMessage>>> _streamControllers = {};

  /// Returns continuous real-time message stream for a specific swap request ID
  Stream<List<ChatMessage>> streamMessages(String requestId) {
    if (!_streamControllers.containsKey(requestId) || _streamControllers[requestId]!.isClosed) {
      _streamControllers[requestId] = StreamController<List<ChatMessage>>.broadcast();
    }
    // Trigger async load if messages not yet fetched
    if (!_messages.containsKey(requestId)) {
      _loadMessagesFromDatabase(requestId);
    } else {
      // Emit current cached messages
      _streamControllers[requestId]?.add(List.from(_messages[requestId]!));
    }
    return _streamControllers[requestId]!.stream;
  }

  /// Returns current typing state of counterparty for a specific request ID
  bool isTyping(String requestId) {
    return _typingStates[requestId] ?? false;
  }

  /// Retrieves list of chat messages for a specific swap request ID synchronously
  List<ChatMessage> getMessages(String requestId) {
    if (!_messages.containsKey(requestId)) {
      _loadMessagesFromDatabase(requestId);
    }
    return _messages[requestId] ?? [];
  }

  /// Load persisted chat messages from DatabaseService
  Future<void> _loadMessagesFromDatabase(String requestId) async {
    final db = await DatabaseService.instance;
    final msgs = await db.getChatMessages(requestId);
    _messages[requestId] = msgs;
    _notifyStreamAndListeners(requestId);
  }

  /// Sends a new message in the chat thread and triggers real-time stream update & counterparty response
  Future<void> sendMessage({
    required String requestId,
    required String text,
    required AppUser senderUser,
    SwapRequest? swapRequest,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;

    final newMessage = ChatMessage(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      requestId: requestId,
      senderId: senderUser.id,
      senderName: senderUser.name,
      text: trimmedText,
      timestamp: DateTime.now(),
      isMe: true,
    );

    if (_messages.containsKey(requestId)) {
      _messages[requestId]!.add(newMessage);
    } else {
      _messages[requestId] = [newMessage];
    }

    _notifyStreamAndListeners(requestId);

    final db = await DatabaseService.instance;
    await db.saveChatMessages(requestId, _messages[requestId]!);

    // Trigger simulated real-time counterparty reply
    _simulateCounterpartyReply(requestId, trimmedText, senderUser, swapRequest);
  }

  /// Simulates background typing and dynamic AI counterparty response
  void _simulateCounterpartyReply(
    String requestId,
    String userMessage,
    AppUser senderUser,
    SwapRequest? swapRequest,
  ) {
    // Determine counterparty details
    String counterpartyId = 'u_counterparty';
    String counterpartyName = 'Book Swapper';

    if (swapRequest != null) {
      if (senderUser.id == swapRequest.requesterId) {
        counterpartyId = swapRequest.targetOwnerId;
        counterpartyName = swapRequest.targetOwnerName;
      } else {
        counterpartyId = swapRequest.requesterId;
        counterpartyName = swapRequest.requesterName;
      }
    }

    // 1. Show typing indicator after a short pause (800ms)
    Timer(const Duration(milliseconds: 800), () {
      _typingStates[requestId] = true;
      notifyListeners();

      // 2. Send reply after dynamic typing duration (1.2s - 2.2s)
      final typingDelay = 1200 + Random().nextInt(1000);
      Timer(Duration(milliseconds: typingDelay), () async {
        _typingStates[requestId] = false;

        final replyText = _generateSmartReply(userMessage, swapRequest);

        final replyMessage = ChatMessage(
          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
          requestId: requestId,
          senderId: counterpartyId,
          senderName: counterpartyName,
          text: replyText,
          timestamp: DateTime.now(),
          isMe: false,
        );

        if (_messages.containsKey(requestId)) {
          _messages[requestId]!.add(replyMessage);
        } else {
          _messages[requestId] = [replyMessage];
        }

        _notifyStreamAndListeners(requestId);

        final db = await DatabaseService.instance;
        await db.saveChatMessages(requestId, _messages[requestId]!);
      });
    });
  }

  /// Generates dynamic context-aware response strings for counterparty simulation
  String _generateSmartReply(String message, SwapRequest? request) {
    final lower = message.toLowerCase();
    final bookTitle = request?.targetBookTitle ?? 'the book';
    final offeredTitle = request?.offeredBookTitle ?? 'your offered book';

    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return "Hi ${request?.requesterName.split(' ').first ?? 'there'}! Happy to connect regarding $bookTitle.";
    } else if (lower.contains('where') || lower.contains('meet') || lower.contains('location') || lower.contains('place')) {
      return "I can meet near the University Central Library or at the main coffee shop in town. What works best for you?";
    } else if (lower.contains('when') || lower.contains('time') || lower.contains('today') || lower.contains('tomorrow')) {
      return "Tomorrow afternoon around 4 PM works great for me! Does that fit your schedule?";
    } else if (lower.contains('condition') || lower.contains('quality') || lower.contains('page')) {
      return "The book is in excellent condition with crisp pages and no markings!";
    } else if (lower.contains('thanks') || lower.contains('thank you') || lower.contains('great')) {
      return "You're welcome! Looking forward to trading $bookTitle for $offeredTitle.";
    } else if (lower.contains('accept') || lower.contains('yes') || lower.contains('agree')) {
      return "Awesome! Let me know your preferred meetup spot to finalize the exchange.";
    } else {
      final responses = [
        "Sounds great! That works for me.",
        "I'm excited to swap $bookTitle with you!",
        "Perfect! Let's arrange the meetup place and time.",
        "Thanks for messaging! I'll bring $bookTitle in great condition.",
        "That sounds fair. Let me know when you are free to meet up!",
      ];
      return responses[Random().nextInt(responses.length)];
    }
  }

  /// Helper to emit data on broadcast stream and notify Flutter listeners
  void _notifyStreamAndListeners(String requestId) {
    if (_streamControllers.containsKey(requestId) && !_streamControllers[requestId]!.isClosed) {
      _streamControllers[requestId]?.add(List.from(_messages[requestId] ?? []));
    }
    notifyListeners();
  }

  @override
  void dispose() {
    for (var controller in _streamControllers.values) {
      controller.close();
    }
    super.dispose();
  }
}
