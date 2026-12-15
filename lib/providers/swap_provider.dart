import 'package:flutter/material.dart';
import '../models/swap_request.dart';
import '../models/app_notification.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// SwapProvider: Manages swap proposals (Incoming, Outgoing, Status changes)
/// Supports dynamic active user filtering, automatic notification generation,
/// and persistence with DatabaseService.
/// ---------------------------------------------------------------------------
class SwapProvider extends ChangeNotifier {
  List<SwapRequest> _requests = [];
  String _currentUserId = 'u_xyz';
  bool _isLoading = true;

  SwapProvider() {
    _loadRequestsFromDatabase();
  }

  bool get isLoading => _isLoading;
  String get currentUserId => _currentUserId;

  /// Updates active user ID for dynamic incoming/outgoing swap request filtering
  void setCurrentUserId(String userId) {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      notifyListeners();
    }
  }

  /// Loads swap requests from local database
  Future<void> _loadRequestsFromDatabase() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseService.instance;
    _requests = await db.getSwapRequests();
    _isLoading = false;
    notifyListeners();
  }

  List<SwapRequest> get allRequests => _requests;

  /// Incoming requests targeting books owned by the specified user
  List<SwapRequest> getIncomingRequests([String? userId]) {
    final activeId = userId ?? _currentUserId;
    return _requests.where((r) => r.targetOwnerId == activeId).toList();
  }

  List<SwapRequest> get incomingRequests => getIncomingRequests();

  /// Outgoing requests submitted by the specified user
  List<SwapRequest> getOutgoingRequests([String? userId]) {
    final activeId = userId ?? _currentUserId;
    return _requests.where((r) => r.requesterId == activeId).toList();
  }

  List<SwapRequest> get outgoingRequests => getOutgoingRequests();

  /// Get specific request by ID
  SwapRequest? getRequestById(String id) {
    try {
      return _requests.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Submit a new swap request proposal & generate user notification
  Future<void> addRequest(SwapRequest request) async {
    _requests.insert(0, request);
    notifyListeners();

    final db = await DatabaseService.instance;
    await db.saveSwapRequests(_requests);

    // Notify the target book owner about the new incoming request proposal
    await db.addNotificationForUser(
      request.targetOwnerId,
      AppNotification(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        userId: request.targetOwnerId,
        title: 'New Swap Request Received',
        body: '${request.requesterName} proposed a swap: "${request.offeredBookTitle}" for your "${request.targetBookTitle}".',
        timeAgo: 'Just now',
        iconData: Icons.swap_horiz_rounded,
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Update request status (e.g. Pending ➔ Accepted or Rejected) & generate user notification
  Future<void> updateRequestStatus(String requestId, String newStatus) async {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      final req = _requests[index];
      _requests[index] = req.copyWith(status: newStatus);
      notifyListeners();

      final db = await DatabaseService.instance;
      await db.saveSwapRequests(_requests);

      // Notify requester of status update
      await db.addNotificationForUser(
        req.requesterId,
        AppNotification(
          id: 'n_${DateTime.now().millisecondsSinceEpoch}',
          userId: req.requesterId,
          title: 'Swap Proposal $newStatus!',
          body: '${req.targetOwnerName} $newStatus your request for "${req.targetBookTitle}".',
          timeAgo: 'Just now',
          iconData: newStatus == 'Accepted' ? Icons.check_circle_outline_rounded : Icons.cancel_outlined,
          createdAt: DateTime.now(),
        ),
      );
    }
  }
}
