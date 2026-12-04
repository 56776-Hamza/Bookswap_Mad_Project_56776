import 'package:flutter/material.dart';
import '../models/swap_request.dart';
import '../core/database/database_service.dart';

/// ---------------------------------------------------------------------------
/// SwapProvider: Manages swap proposals (Incoming, Outgoing, Status changes)
/// Fully integrated with DatabaseService for local data persistence.
/// ---------------------------------------------------------------------------
class SwapProvider extends ChangeNotifier {
  List<SwapRequest> _requests = [];
  bool _isLoading = true;

  SwapProvider() {
    _loadRequestsFromDatabase();
  }

  bool get isLoading => _isLoading;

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

  /// Incoming requests targeting books owned by current user ('u_xyz')
  List<SwapRequest> get incomingRequests {
    return _requests.where((r) => r.targetOwnerId == 'u_xyz').toList();
  }

  /// Outgoing requests submitted by current user ('u_xyz')
  List<SwapRequest> get outgoingRequests {
    return _requests.where((r) => r.requesterId == 'u_xyz').toList();
  }

  /// Get specific request by ID
  SwapRequest? getRequestById(String id) {
    try {
      return _requests.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Submit a new swap request proposal & persist to DatabaseService
  Future<void> addRequest(SwapRequest request) async {
    _requests.insert(0, request);
    notifyListeners();
    final db = await DatabaseService.instance;
    await db.saveSwapRequests(_requests);
  }

  /// Update request status (e.g. Pending ➔ Accepted or Rejected) & persist
  Future<void> updateRequestStatus(String requestId, String newStatus) async {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(status: newStatus);
      notifyListeners();
      final db = await DatabaseService.instance;
      await db.saveSwapRequests(_requests);
    }
  }
}
