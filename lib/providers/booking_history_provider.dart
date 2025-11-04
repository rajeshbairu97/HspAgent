// providers/booking_history_provider.dart
import 'package:flutter/foundation.dart';
import '../api/booking_history_api.dart';
import '../models/booking_history_model.dart';
import '../models/cancel_token_response.dart';

class BookingHistoryProvider with ChangeNotifier {
  final BookingHistoryApi _api = BookingHistoryApi();

  List<BookingHistory> _bookings = [];
  bool _loading = false;
  String _error = '';

  List<BookingHistory> get bookings => _bookings;
  bool get loading => _loading;
  String get error => _error;

  // Get bookings history
  Future<void> getBookingsHistory(int userId) async {
    _setLoading(true);
    _error = '';

    try {
      final response = await _api.getBookingsHistory(userId);

      if (response.code == 200) {
        _bookings = response.bookingsList;
        _error = '';
      } else {
        _error = 'Failed to load bookings';
      }
    } catch (e) {
      _error = 'Network error: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  // Cancel token
  Future<CancelTokenResponse> cancelToken(int bookingId, int cancelledBy) async {
    try {
      return await _api.cancelToken(bookingId, cancelledBy);
    } catch (e) {
      return CancelTokenResponse(code: 195, message: 'Network error', transactionDetails: []);
    }
  }

  // Update refund ID
  Future<void> updateRefundId(int paymentId, String refundId) async {
    try {
      await _api.updateRefundId(paymentId, refundId);
    } catch (e) {
      print('Error updating refund ID: $e');
    }
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }
}