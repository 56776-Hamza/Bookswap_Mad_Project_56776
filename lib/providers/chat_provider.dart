import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/app_user.dart';
import '../models/swap_request.dart';
import '../core/database/database_service.dart';
import '../core/services/multi_transport_chat_service.dart';

/// ---------------------------------------------------------------------------
/// ChatProvider: Real-Time Multi-Transport Cross-Device Chat Engine
/// Manages in-app message streams, multi-transport connections (Mobile Data,
/// Wi-Fi Direct / Local LAN, and Bluetooth / P2P Sockets), background typing,
/// real-time peer message broadcast, and fallback counterparty simulation.
/// ---------------------------------------------------------------------------
class ChatProvider extends ChangeNotifier {
  final Map<String, List<ChatMessage>> _messages = {};
  final Map<String, bool> _typingStates = {};
  final Map<String, StreamController<List<ChatMessage>>> _streamControllers = {};

  final MultiTransportChatService _multiTransportService = MultiTransportChatService();
  StreamSubscription<Map<String, dynamic>>? _socketMessageSubscription;
  StreamSubscription<List<DiscoveredPeer>>? _peerDiscoverySubscription;

  ChatProvider() {
    _initMultiTransport();
  }

  /// Initializes real-time socket message listeners across devices
  void _initMultiTransport() {
    _socketMessageSubscription = _multiTransportService.onMessageReceived.listen((data) async {
      final requestId = data['requestId'] as String? ?? 'general';
      final senderId = data['senderId'] as String? ?? 'remote_peer';
      final senderName = data['senderName'] as String? ?? 'Swapper Peer';
      final text = data['text'] as String? ?? '';
      final timestampStr = data['timestamp'] as String?;
      final timestamp = timestampStr != null ? DateTime.parse(timestampStr) : DateTime.now();

      final incomingMsg = ChatMessage(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        requestId: requestId,
        senderId: senderId,
        senderName: senderName,
        text: text,
        timestamp: timestamp,
        isMe: false,
      );

      if (_messages.containsKey(requestId)) {
        _messages[requestId]!.add(incomingMsg);
      } else {
        _messages[requestId] = [incomingMsg];
      }

      _notifyStreamAndListeners(requestId);

      final db = await DatabaseService.instance;
      await db.saveChatMessages(requestId, _messages[requestId]!);
    });

    _peerDiscoverySubscription = _multiTransportService.onPeersDiscovered.listen((_) {
      notifyListeners();
    });
  }

  // Multi-Transport Getters
  ChatTransportMode get activeTransportMode => _multiTransportService.currentMode;
  String get connectionStatus => _multiTransportService.statusMessage;
  bool get isConnectedToPeer => _multiTransportService.isConnected;
  bool get isHost => _multiTransportService.isHost;
  List<DiscoveredPeer> get discoveredPeers => _multiTransportService.activeDiscoveredPeers;

  Future<String?> get myLocalIp => _multiTransportService.getLocalIpAddress();

  /// Changes transport mode (Mobile Data, Wi-Fi Direct / Local LAN, Bluetooth)
  void setTransportMode(ChatTransportMode mode) {
    _multiTransportService.setTransportMode(mode);
    notifyListeners();
  }

  /// Starts hosting a TCP Server on local IP (Port 8888) for incoming peer connections
  Future<bool> startHostServer({String? userDeviceName}) async {
    final success = await _multiTransportService.startHostServer(userDeviceName: userDeviceName);
    notifyListeners();
    return success;
  }

  /// Connects to a host peer device via target IP address
  Future<bool> connectToPeer(String hostIp) async {
    final success = await _multiTransportService.connectToPeer(hostIp.trim());
    notifyListeners();
    return success;
  }

  /// Triggers UDP discovery scan across local Wi-Fi / Hotspot network
  Future<void> startUdpDiscovery({required String deviceName, required String userId}) async {
    await _multiTransportService.startUdpDiscovery(deviceName: deviceName, userId: userId);
    notifyListeners();
  }

  /// Stops all active server/client socket connections
  Future<void> disconnectPeer() async {
    await _multiTransportService.stopAllConnections();
    notifyListeners();
  }

  /// Returns continuous real-time message stream for a specific swap request ID
  Stream<List<ChatMessage>> streamMessages(String requestId) {
    if (!_streamControllers.containsKey(requestId) || _streamControllers[requestId]!.isClosed) {
      _streamControllers[requestId] = StreamController<List<ChatMessage>>.broadcast();
    }
    if (!_messages.containsKey(requestId)) {
      _loadMessagesFromDatabase(requestId);
    } else {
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

  /// Sends a new message, transmits across active cross-device socket, & falls back to AI simulation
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

    // Transmit over real cross-device socket transport
    final sentOverSocket = await _multiTransportService.sendCrossDeviceMessage({
      'requestId': requestId,
      'senderId': senderUser.id,
      'senderName': senderUser.name,
      'text': trimmedText,
      'timestamp': newMessage.timestamp.toIso8601String(),
    });

    // If no real cross-device peer is connected, trigger simulated reply for single-device test
    if (!sentOverSocket && !_multiTransportService.isConnected) {
      _simulateCounterpartyReply(requestId, trimmedText, senderUser, swapRequest);
    }
  }

  /// Simulates background typing and dynamic AI counterparty response when offline
  void _simulateCounterpartyReply(
    String requestId,
    String userMessage,
    AppUser senderUser,
    SwapRequest? swapRequest,
  ) {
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

    Timer(const Duration(milliseconds: 800), () {
      _typingStates[requestId] = true;
      notifyListeners();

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
    _socketMessageSubscription?.cancel();
    _peerDiscoverySubscription?.cancel();
    _multiTransportService.dispose();
    for (var controller in _streamControllers.values) {
      controller.close();
    }
    super.dispose();
  }
}
