import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// ChatProvider: Manages in-app message streams for each active swap request
/// Integrated with DatabaseService for persistent chat history across sessions.
/// ---------------------------------------------------------------------------
class ChatProvider extends ChangeNotifier {
  final Map<String, List<ChatMessage>> _messages = {};

  /// Retrieves list of chat messages for a specific swap request ID
  List<ChatMessage> getMessages(String requestId) {
    if (!_messages.containsKey(requestId)) {
      _loadMessagesFromDatabase(requestId);
    }
    return _messages[requestId] ?? [];
  }

  /// Load persisted chat messages for a specific swap request
  Future<void> _loadMessagesFromDatabase(String requestId) async {
    final db = await DatabaseService.instance;
    final msgs = await db.getChatMessages(requestId);
    _messages[requestId] = msgs;
    notifyListeners();
  }

  /// Sends a new message in the chat thread & persists to DatabaseService
  Future<void> sendMessage(String requestId, String text) async {
    if (text.trim().isEmpty) return;

    final newMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      requestId: requestId,
      senderId: 'u_xyz',
      senderName: 'XYZ',
      text: text.trim(),
      timestamp: DateTime.now(),
      isMe: true,
    );

    if (_messages.containsKey(requestId)) {
      _messages[requestId]!.add(newMessage);
    } else {
      _messages[requestId] = [newMessage];
    }

    notifyListeners();

    final db = await DatabaseService.instance;
    await db.saveChatMessages(requestId, _messages[requestId]!);
  }
}
