import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/user_avatar.dart';
import '../core/services/multi_transport_chat_service.dart';
import '../models/chat_message.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/swap_provider.dart';

/// ---------------------------------------------------------------------------
/// Screen 9: Direct Chat & Negotiation Screen
/// Live 1-on-1 message thread between book swap participants.
/// Supports real-time cross-device messaging over Mobile Data, Wi-Fi LAN,
/// and Bluetooth P2P, with peer discovery, typing indicators, and local persistence.
/// ---------------------------------------------------------------------------
class ChatScreen extends StatefulWidget {
  final String requestId;

  const ChatScreen({
    super.key,
    required this.requestId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _ipController = TextEditingController(text: '192.168.1.10');

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _ipController.dispose();
    super.dispose();
  }

  /// Automatically scrolls ListView to bottom on message list change or message send
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Sends typed text message across active transport socket & clears input controller field
  void _sendMessage() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final swapProvider = Provider.of<SwapProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    final currentUser = authProvider.currentUser;
    final swapRequest = swapProvider.getRequestById(widget.requestId);
    final text = _textController.text.trim();

    if (text.isNotEmpty) {
      chatProvider.sendMessage(
        requestId: widget.requestId,
        text: text,
        senderUser: currentUser,
        swapRequest: swapRequest,
      );
      _textController.clear();
      _scrollToBottom();
    }
  }

  /// Displays the Multi-Transport Network Connection Controller modal
  void _showTransportManagerDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final chatProvider = Provider.of<ChatProvider>(context);
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            final isDark = Theme.of(context).brightness == Brightness.dark;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(modalContext).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Icon(Icons.hub_rounded, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'Cross-Device Multi-Transport Chat',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Connect with another phone running BookSwap via Mobile Data, Wi-Fi LAN / Hotspot, or Bluetooth P2P.',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Transport Mode Selector
                    const Text(
                      '1. Select Connectivity Channel',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildTransportChip(
                          ctx,
                          'Data',
                          Icons.cell_tower_rounded,
                          ChatTransportMode.mobileData,
                          chatProvider.activeTransportMode,
                        ),
                        const SizedBox(width: 8),
                        _buildTransportChip(
                          ctx,
                          'Wi-Fi LAN',
                          Icons.wifi_rounded,
                          ChatTransportMode.wifiDirect,
                          chatProvider.activeTransportMode,
                        ),
                        const SizedBox(width: 8),
                        _buildTransportChip(
                          ctx,
                          'Bluetooth',
                          Icons.bluetooth_rounded,
                          ChatTransportMode.bluetooth,
                          chatProvider.activeTransportMode,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Active Host Status & Local IP Address
                    FutureBuilder<String?>(
                      future: chatProvider.myLocalIp,
                      builder: (context, snapshot) {
                        final localIp = snapshot.data ?? 'Scanning IP...';
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.primaryLight.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.phonelink_ring_rounded, color: AppColors.primary, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Your Device Local IP: $localIp:8888',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: chatProvider.isHost ? Colors.green : AppColors.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  icon: Icon(chatProvider.isHost ? Icons.check_circle : Icons.sensors_rounded, color: Colors.white, size: 18),
                                  label: Text(
                                    chatProvider.isHost ? 'Host Server Running (Listening for Peers)' : 'Host Chat Room on this Device',
                                    style: const TextStyle(color: Colors.white, fontSize: 13),
                                  ),
                                  onPressed: () async {
                                    await chatProvider.startHostServer(userDeviceName: authProvider.currentUser.name);
                                    setModalState(() {});
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Direct Connect to Host IP
                    const Text(
                      '2. Connect directly to another Phone IP',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ipController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Peer IP Address',
                              hintText: 'e.g. 192.168.1.12',
                              prefixIcon: Icon(Icons.lan_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () async {
                            final success = await chatProvider.connectToPeer(_ipController.text);
                            setModalState(() {});
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(success ? 'Connected to Peer!' : 'Connection failed. Ensure host server is running.'),
                                  backgroundColor: success ? Colors.green : Colors.red,
                                ),
                              );
                            }
                          },
                          child: const Text('Connect', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Local Wi-Fi Discovery Scan Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '3. Local Network Discovery',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.radar_rounded, size: 18),
                          label: const Text('Scan Local Peers'),
                          onPressed: () {
                            chatProvider.startUdpDiscovery(
                              deviceName: authProvider.currentUser.name,
                              userId: authProvider.currentUser.id,
                            );
                            setModalState(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    if (chatProvider.discoveredPeers.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'No nearby BookSwap devices discovered yet. Tap "Scan Local Peers" or host a room.',
                          style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: chatProvider.discoveredPeers.length,
                        itemBuilder: (context, index) {
                          final peer = chatProvider.discoveredPeers[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.devices_other_rounded, color: AppColors.primary),
                              title: Text(peer.deviceName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('IP: ${peer.ipAddress}:${peer.port}'),
                              trailing: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                onPressed: () async {
                                  await chatProvider.connectToPeer(peer.ipAddress);
                                  setModalState(() {});
                                },
                                child: const Text('Connect', style: TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 16),

                    // Connection Status Footer Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: chatProvider.isConnectedToPeer
                            ? Colors.green.withValues(alpha: 0.15)
                            : Colors.orange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            chatProvider.isConnectedToPeer ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                            color: chatProvider.isConnectedToPeer ? Colors.green : Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Status: ${chatProvider.connectionStatus}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: chatProvider.isConnectedToPeer ? Colors.green : Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTransportChip(
    BuildContext context,
    String label,
    IconData icon,
    ChatTransportMode mode,
    ChatTransportMode activeMode,
  ) {
    final isSelected = (mode == activeMode);
    return ChoiceChip(
      avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.primary),
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (selected) {
        if (selected) {
          Provider.of<ChatProvider>(context, listen: false).setTransportMode(mode);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final swapProvider = Provider.of<SwapProvider>(context);
    final chatProvider = Provider.of<ChatProvider>(context);

    final currentUser = authProvider.currentUser;
    final request = swapProvider.getRequestById(widget.requestId);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final isUserRequester = (request?.requesterId == currentUser.id);
    final counterpartyName = isUserRequester
        ? (request?.targetOwnerName ?? 'Book Owner')
        : (request?.requesterName ?? 'Book Swapper');
    final counterpartyAvatar = isUserRequester
        ? 'https://i.pravatar.cc/150?img=5'
        : (request?.requesterAvatar ?? 'https://i.pravatar.cc/150?img=12');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              children: [
                UserAvatar(
                  imageUrl: counterpartyAvatar,
                  name: counterpartyName,
                  radius: 20,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      color: chatProvider.isConnectedToPeer ? Colors.green : Colors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.darkSurface : Colors.white,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      counterpartyName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _showTransportManagerDialog(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: chatProvider.isConnectedToPeer
                              ? Colors.green.withValues(alpha: 0.15)
                              : Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              chatProvider.activeTransportMode == ChatTransportMode.wifiDirect
                                  ? Icons.wifi
                                  : (chatProvider.activeTransportMode == ChatTransportMode.bluetooth
                                      ? Icons.bluetooth
                                      : Icons.cell_tower),
                              size: 10,
                              color: chatProvider.isConnectedToPeer ? Colors.green : Colors.orange,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              chatProvider.isConnectedToPeer ? 'Live Socket' : 'Local / AI',
                              style: TextStyle(
                                fontSize: 9,
                                color: chatProvider.isConnectedToPeer ? Colors.green : Colors.orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  request != null ? 'Swap: ${request.targetBookTitle}' : 'Book Swap Discussion',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Multi-Transport Network & Socket Manager Button
          IconButton(
            icon: Icon(
              chatProvider.isConnectedToPeer ? Icons.wifi_tethering_rounded : Icons.cell_tower_rounded,
              color: chatProvider.isConnectedToPeer ? Colors.green : AppColors.primary,
            ),
            tooltip: 'Multi-Transport Network Settings',
            onPressed: () => _showTransportManagerDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.phone_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Calling $counterpartyName via in-app audio...')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Transport Status & Public Safety Disclaimer Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.accent.withValues(alpha: 0.12),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, size: 18, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      chatProvider.isConnectedToPeer
                          ? 'Cross-device socket connected! (${chatProvider.connectionStatus})'
                          : 'Meet in public places. Tap top tower icon to connect directly via Data/Wi-Fi/Bluetooth.',
                      style: const TextStyle(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            // Live Stream Chat Messages History List
            Expanded(
              child: StreamBuilder<List<ChatMessage>>(
                stream: chatProvider.streamMessages(widget.requestId),
                builder: (context, snapshot) {
                  final messages = snapshot.data ?? chatProvider.getMessages(widget.requestId);

                  if (messages.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 48,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No messages yet',
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Send a message to start the negotiation!',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  _scrollToBottom();

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = (msg.senderId == currentUser.id) ||
                          (msg.isMe && (msg.senderId.isEmpty || msg.senderId == currentUser.id));
                      return _buildMessageBubble(msg, isMe, isDark, counterpartyName);
                    },
                  );
                },
              ),
            ),

            // Real-Time Typing Indicator Banner
            Consumer<ChatProvider>(
              builder: (context, chat, child) {
                if (!chat.isTyping(widget.requestId)) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$counterpartyName is typing...',
                        style: const TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Message Composition Input Area
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Photo/Location sharing attached.')),
                      );
                    },
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper widget to build chat bubbles for sent vs received messages
  Widget _buildMessageBubble(ChatMessage msg, bool isMe, bool isDark, String counterpartyName) {
    final timeStr = TimeOfDay.fromDateTime(msg.timestamp).format(context);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isMe
              ? AppColors.primary
              : (isDark ? AppColors.darkSurface : Colors.grey[200]),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe && msg.senderName.isNotEmpty) ...[
              Text(
                msg.senderName,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(
              msg.text,
              style: TextStyle(
                color: isMe
                    ? Colors.white
                    : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              timeStr,
              style: TextStyle(
                color: isMe
                    ? Colors.white70
                    : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
