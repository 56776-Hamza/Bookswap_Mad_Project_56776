import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

/// Supported transport channels for cross-device communication
enum ChatTransportMode {
  mobileData, // Cloud / WebSocket / Data Connection
  wifiDirect, // Wi-Fi / Hotspot LAN Sockets
  bluetooth,  // Bluetooth P2P / Local Direct Sockets
}

/// Discovered network peer entry
class DiscoveredPeer {
  final String ipAddress;
  final String deviceName;
  final String userId;
  final int port;
  final DateTime lastSeen;

  DiscoveredPeer({
    required this.ipAddress,
    required this.deviceName,
    required this.userId,
    required this.port,
    required this.lastSeen,
  });
}

/// ---------------------------------------------------------------------------
/// MultiTransportChatService
/// Manages real-time cross-device socket connections across Mobile Data,
/// Wi-Fi Direct / Local LAN, and Bluetooth / P2P direct channels.
/// Provides automatic UDP broadcast peer discovery and TCP stream messaging.
/// ---------------------------------------------------------------------------
class MultiTransportChatService {
  static const int tcpPort = 8888;
  static const int udpDiscoveryPort = 8889;

  ChatTransportMode _currentMode = ChatTransportMode.wifiDirect;
  String _statusMessage = 'Offline';
  bool _isHost = false;

  ServerSocket? _serverSocket;
  final List<Socket> _connectedSockets = [];
  RawDatagramSocket? _udpSocket;
  Timer? _discoveryBroadcastTimer;

  final StreamController<Map<String, dynamic>> _incomingMessageController =
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<List<DiscoveredPeer>> _peerDiscoveryController =
      StreamController<List<DiscoveredPeer>>.broadcast();

  final Map<String, DiscoveredPeer> _discoveredPeers = {};

  ChatTransportMode get currentMode => _currentMode;
  String get statusMessage => _statusMessage;
  bool get isHost => _isHost;
  bool get isConnected => _connectedSockets.isNotEmpty || _isHost;

  Stream<Map<String, dynamic>> get onMessageReceived => _incomingMessageController.stream;
  Stream<List<DiscoveredPeer>> get onPeersDiscovered => _peerDiscoveryController.stream;

  List<DiscoveredPeer> get activeDiscoveredPeers => _discoveredPeers.values.toList();

  /// Sets transport mode (Mobile Data, Wi-Fi Direct, Bluetooth)
  void setTransportMode(ChatTransportMode mode) {
    _currentMode = mode;
    _statusMessage = 'Transport mode set to: ${_getModeName(mode)}';
  }

  String _getModeName(ChatTransportMode mode) {
    switch (mode) {
      case ChatTransportMode.mobileData:
        return 'Mobile Data / Cloud';
      case ChatTransportMode.wifiDirect:
        return 'Wi-Fi / Hotspot LAN';
      case ChatTransportMode.bluetooth:
        return 'Bluetooth P2P';
    }
  }

  /// Discovers active local IPv4 address (e.g., 192.168.x.x)
  Future<String?> getLocalIpAddress() async {
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (!addr.isLoopback && addr.type == InternetAddressType.IPv4) {
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting local IP: $e');
    }
    return null;
  }

  /// Starts hosting a TCP socket server on the active device
  Future<bool> startHostServer({String? userDeviceName}) async {
    await stopAllConnections();
    try {
      final localIp = await getLocalIpAddress() ?? '0.0.0.0';
      _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, tcpPort);
      _isHost = true;
      _statusMessage = 'Hosting server on $localIp:$tcpPort';

      _serverSocket!.listen(
        (Socket socket) {
          debugPrint('Peer connected from ${socket.remoteAddress.address}:${socket.remotePort}');
          _connectedSockets.add(socket);
          _statusMessage = 'Connected to peer @ ${socket.remoteAddress.address}';
          _listenToSocketData(socket);
        },
        onError: (error) {
          _statusMessage = 'Server error: $error';
        },
        onDone: () {
          _statusMessage = 'Server stopped';
          _isHost = false;
        },
      );

      return true;
    } catch (e) {
      _statusMessage = 'Failed to start host server: $e';
      _isHost = false;
      return false;
    }
  }

  /// Connects to a host peer device using their IP address
  Future<bool> connectToPeer(String hostIp) async {
    await stopAllConnections();
    try {
      _statusMessage = 'Connecting to $hostIp:$tcpPort...';
      final socket = await Socket.connect(
        hostIp,
        tcpPort,
        timeout: const Duration(seconds: 5),
      );

      _connectedSockets.add(socket);
      _isHost = false;
      _statusMessage = 'Connected to host peer @ $hostIp';

      _listenToSocketData(socket);
      return true;
    } catch (e) {
      _statusMessage = 'Failed to connect to $hostIp: $e';
      return false;
    }
  }

  /// Listens for incoming socket data stream and parses newline-delimited JSON frames
  void _listenToSocketData(Socket socket) {
    StringBuffer buffer = StringBuffer();

    socket.listen(
      (List<int> data) {
        final text = utf8.decode(data);
        buffer.write(text);

        final rawStr = buffer.toString();
        if (rawStr.contains('\n')) {
          final lines = rawStr.split('\n');
          // Process completed lines
          for (int i = 0; i < lines.length - 1; i++) {
            final line = lines[i].trim();
            if (line.isNotEmpty) {
              try {
                final Map<String, dynamic> jsonMap = jsonDecode(line);
                _incomingMessageController.add(jsonMap);
              } catch (e) {
                debugPrint('Failed to parse socket JSON payload: $e');
              }
            }
          }
          // Retain buffer tail
          buffer = StringBuffer(lines.last);
        }
      },
      onError: (error) {
        _connectedSockets.remove(socket);
        _statusMessage = 'Peer disconnected (error)';
      },
      onDone: () {
        _connectedSockets.remove(socket);
        _statusMessage = 'Peer disconnected';
      },
    );
  }

  /// Sends a cross-device JSON message over all active TCP socket channels
  Future<bool> sendCrossDeviceMessage(Map<String, dynamic> messageJson) async {
    if (_connectedSockets.isEmpty) {
      return false;
    }

    try {
      final jsonString = '${jsonEncode(messageJson)}\n';
      final bytes = utf8.encode(jsonString);

      List<Socket> closedSockets = [];
      for (var socket in _connectedSockets) {
        try {
          socket.add(bytes);
          await socket.flush();
        } catch (e) {
          closedSockets.add(socket);
        }
      }

      for (var cs in closedSockets) {
        _connectedSockets.remove(cs);
      }

      return _connectedSockets.isNotEmpty;
    } catch (e) {
      debugPrint('Error broadcasting message across socket transport: $e');
      return false;
    }
  }

  /// Starts UDP Broadcast scanning and discovery on local network
  Future<void> startUdpDiscovery({required String deviceName, required String userId}) async {
    try {
      _udpSocket?.close();
      _udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, udpDiscoveryPort);
      _udpSocket!.broadcastEnabled = true;

      _udpSocket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          Datagram? dg = _udpSocket!.receive();
          if (dg != null) {
            try {
              final payload = utf8.decode(dg.data);
              final map = jsonDecode(payload) as Map<String, dynamic>;
              if (map['type'] == 'bookswap_discovery_ping') {
                final peerIp = dg.address.address;
                final peerUser = map['userId'] as String? ?? 'Unknown';
                final peerName = map['deviceName'] as String? ?? 'BookSwap Device';

                final peer = DiscoveredPeer(
                  ipAddress: peerIp,
                  deviceName: peerName,
                  userId: peerUser,
                  port: tcpPort,
                  lastSeen: DateTime.now(),
                );

                _discoveredPeers[peerIp] = peer;
                _peerDiscoveryController.add(_discoveredPeers.values.toList());
              }
            } catch (_) {}
          }
        }
      });

      // Broadcast periodic pings every 3 seconds
      _discoveryBroadcastTimer?.cancel();
      _discoveryBroadcastTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
        final myIp = await getLocalIpAddress();
        if (myIp != null) {
          final pingMsg = jsonEncode({
            'type': 'bookswap_discovery_ping',
            'userId': userId,
            'deviceName': deviceName,
            'ip': myIp,
          });
          final bytes = utf8.encode(pingMsg);
          _udpSocket?.send(bytes, InternetAddress('255.255.255.255'), udpDiscoveryPort);
        }
      });
    } catch (e) {
      debugPrint('UDP discovery initialization error: $e');
    }
  }

  /// Stops all active sockets, server listeners, and UDP broadcasts
  Future<void> stopAllConnections() async {
    _discoveryBroadcastTimer?.cancel();
    _udpSocket?.close();
    _udpSocket = null;

    for (var socket in _connectedSockets) {
      try {
        await socket.close();
      } catch (_) {}
    }
    _connectedSockets.clear();

    try {
      await _serverSocket?.close();
    } catch (_) {}
    _serverSocket = null;

    _isHost = false;
    _statusMessage = 'Disconnected';
  }

  void dispose() {
    stopAllConnections();
    _incomingMessageController.close();
    _peerDiscoveryController.close();
  }
}
