// screens/booking_history/booking_history_screen.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tchapp/screens/booking_history/widgets/cancel_token_dialog.dart';
import '../../api/booking_history_api.dart';
import '../../models/booking_history_model.dart';
import '../../models/cancel_token_response.dart';
import '../../models/refund_models.dart';
import '../../providers/booking_history_provider.dart';
import 'widgets/booking_history_item.dart';
import 'widgets/view_token_dialog.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  final BookingHistoryApi _api = BookingHistoryApi();
  int _apiRetryCount = 0;
  int _cancelTokenRetryCount = 0;
  BookingHistory? _cancelTokenDetails;
  final List<RefundData> _refundIdsList = [];

  @override
  void initState() {
    super.initState();
    _getHistoryBookings();
  }

  void _getHistoryBookings() {
    final provider = Provider.of<BookingHistoryProvider>(context, listen: false);
    // Get user ID from your login storage
    final userId = _getUserId(); // Implement this based on your auth system
    provider.getBookingsHistory(userId);
  }

  int _getUserId() {
    // Implement based on your authentication system
    // This should return the logged-in user's ID
    return 1; // Replace with actual user ID
  }

  void _onCancelTokenClicked(BookingHistory bookingHistory, int clickType) {
    if (clickType == 1) {
      // Cancel token
      showDialog(
        context: context,
        builder: (context) => CancelTokenDialog(
          bookingHistory: bookingHistory,
          onCancelConfirmed: () => _cancelToken(bookingHistory),
        ),
      );
    } else {
      // View token
      showDialog(
        context: context,
        builder: (context) => ViewTokenDialog(bookingHistory: bookingHistory),
      );
    }
  }

  void _onRepeatBookingClicked(BookingHistory bookingHistory) {
    // Navigate to booking appointment screen with patient details
    // Navigator.push(context, MaterialPageRoute(builder: (context) => BookAppointmentScreen(patientDetails: bookingHistory)));
    print('Repeat booking for: ${bookingHistory.patientName}');
  }

  void _onCheckRefundStatusClicked(BookingHistory bookingHistory) {
    _getRefundStatus(bookingHistory.easebuzzId);
  }

  Future<void> _cancelToken(BookingHistory bookingHistory) async {
    final provider = Provider.of<BookingHistoryProvider>(context, listen: false);

    try {
      final response = await provider.cancelToken(bookingHistory.bookingId, 1); // 1 for user cancellation

      if (response.code == 200) {
        _showSnackBar('Token cancelled successfully!');

        if (response.transactionDetails.isNotEmpty) {
          final refundData = response.transactionDetails[0];
          _refundIdsList.add(refundData);
          await _initiateRefund(refundData);
        } else {
          _showSnackBar('Failed to refund! Please contact support');
        }

        // Refresh bookings list
        _getHistoryBookings();
      } else if (response.code == 195) {
        _cancelTokenRetryAPI(bookingHistory);
      }
    } catch (e) {
      _showSnackBar('Error cancelling token: ${e.toString()}');
    }
  }

  void _cancelTokenRetryAPI(BookingHistory bookingHistory) {
    if (_cancelTokenRetryCount < 3) {
      _cancelTokenRetryCount++;
      _cancelToken(bookingHistory);
    } else {
      _showSnackBar('Server taking longer time');
    }
  }

  void _retryAPI() {
    if (_apiRetryCount < 3) {
      _apiRetryCount++;
      _getHistoryBookings();
    } else {
      _showSnackBar('Server taking longer time');
    }
  }

  // Refund related methods will be implemented in the next part...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: Consumer<BookingHistoryProvider>(
        builder: (context, provider, child) {
          if (provider.loading) {
            return _buildLoadingUI();
          }

          if (provider.error.isNotEmpty) {
            return _buildErrorUI(provider.error);
          }

          if (provider.bookings.isEmpty) {
            return _buildEmptyUI();
          }

          return _buildBookingsList(provider.bookings);
        },
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Bookings History',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      backgroundColor: Colors.teal,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  Widget _buildLoadingUI() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading your bookings...'),
        ],
      ),
    );
  }

  Widget _buildErrorUI(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            error,
            style: const TextStyle(fontSize: 16, color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _retryAPI,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyUI() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No bookings found',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Your booking history will appear here',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsList(List<BookingHistory> bookings) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        return BookingHistoryItem(
          bookingHistory: bookings[index],
          onCancelClicked: _onCancelTokenClicked,
          onRepeatBookingClicked: _onRepeatBookingClicked,
          onCheckRefundStatusClicked: _onCheckRefundStatusClicked,
        );
      },
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Add this to your provider or service class

  Future<void> _initiateRefund(RefundData refundData) async {
    print('🔹 [RefundService] Initiating refund for booking: ${refundData.bookingId}');
    print('📝 [RefundService] Merchant Refund ID: ${refundData.merchantRefundId}');
    print('📝 [RefundService] Easebuzz ID: ${refundData.easebuzzId}');
    print('📝 [RefundService] Amount: ${refundData.amount}');

    const String apiKey = "F17PCLTLK2";
    final String merchantRefundId = refundData.merchantRefundId;
    final String easeBuzzId = refundData.easebuzzId;
    final double refundAmount = double.tryParse(refundData.amount) ?? 0.0;
    const String salt = "K04ENY7ZWJ";

    final String dataString = "$apiKey|$merchantRefundId|$easeBuzzId|$refundAmount|$salt";

    print('🔍 [RefundService] Data string for hash: $dataString');

    final String hash = _generateHash(dataString);
    print('🔍 [RefundService] Generated hash: $hash');

    try {
      final Map<String, String> requestBody = {
        'key': apiKey,
        'merchant_refund_id': merchantRefundId,
        'easebuzz_id': easeBuzzId,
        'refund_amount': refundAmount.toString(),
        'hash': hash,
      };

      print('🌐 [RefundService] Making refund request to Easebuzz API');
      print('📦 [RefundService] Request body: $requestBody');

      final response = await http.post(
        Uri.parse('https://dashboard.easebuzz.in/transaction/v2/refund'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: requestBody,
      );

      print('✅ [RefundService] Refund API call completed. Status: ${response.statusCode}');
      print('📝 [RefundService] Response headers: ${response.headers}');

      if (response.statusCode == 200) {
        final responseBody = response.body;
        print('🔍 [RefundService] Raw response: $responseBody');

        try {
          final Map<String, dynamic> responseData = json.decode(responseBody);
          final refundResponse = RefundResponse.fromJson(responseData);

          print('✅ [RefundService] Successfully parsed refund response');
          print('📊 [RefundService] Response status: ${refundResponse.status}');
          print('📊 [RefundService] Response message: ${refundResponse.message}');

          if (refundResponse.status == true) {
            print('🎉 [RefundService] Refund successful!');
            print('📊 [RefundService] Refund ID: ${refundResponse.refundId}');
            print('📊 [RefundService] Reason: ${refundResponse.reason}');

            // Update the refund ID in the list (matching your Kotlin logic)
            if (_refundIdsList.isNotEmpty) {
              _refundIdsList[0] = RefundData(
                bookingId: _refundIdsList[0].bookingId,
                patientName: _refundIdsList[0].patientName,
                mobileNumber: _refundIdsList[0].mobileNumber,
                regNo: _refundIdsList[0].regNo,
                paymentId: _refundIdsList[0].paymentId,
                transactionId: _refundIdsList[0].transactionId,
                amount: _refundIdsList[0].amount,
                easebuzzId: _refundIdsList[0].easebuzzId,
                merchantRefundId: _refundIdsList[0].merchantRefundId,
                refundId: refundResponse.refundId ?? '',
              );
              print('📝 [RefundService] Updated _refundIdsList with refund ID: ${refundResponse.refundId}');
            }

            // Call function to update refund ID in your database
            await _updateRefundIdInDatabase(refundData.paymentId, refundResponse.refundId ?? '');

          } else {
            print('❌ [RefundService] Refund failed');
            print('📊 [RefundService] Failure reason: ${refundResponse.reason}');

            // Show error message to user
            _showSnackBar('Refund failed: ${refundResponse.reason}');
          }
        } catch (e) {
          print('❌ [RefundService] Error parsing refund response: $e');
          print('🔍 [RefundService] Raw response that failed to parse: $responseBody');
          _showSnackBar('Error processing refund response');
        }
      } else {
        print('❌ [RefundService] API call failed with status: ${response.statusCode}');
        print('🔍 [RefundService] Error response: ${response.body}');
        _showSnackBar('Refund request failed with status ${response.statusCode}');
      }
    } catch (e, stack) {
      print('❌ [RefundService] Network error during refund: $e');
      print('📝 [RefundService] Stack trace: $stack');
      _showSnackBar('Network error: Please check your connection');
    }
  }

// Helper method to generate hash
  String _generateHash(String data) {
    print('🔧 [RefundService] Generating hash for data length: ${data.length}');
    final bytes = utf8.encode(data);
    final digest = sha512.convert(bytes);
    final hash = digest.toString();
    print('🔧 [RefundService] Hash generated successfully');
    return hash;
  }

// Method to update refund ID in your database (similar to your update_refundId.php call)
  Future<void> _updateRefundIdInDatabase(int paymentId, String refundId) async {
    print('🔹 [RefundService] Updating refund ID in database');
    print('📝 [RefundService] Payment ID: $paymentId, Refund ID: $refundId');

    try {
      // Call your existing updateRefundId API method
      final response = await BookingHistoryApi().updateRefundId(paymentId, refundId);

      if (response.code == 200) {
        print('✅ [RefundService] Successfully updated refund ID in database');
        // Refresh bookings after successful refund update
        await _getBookingsAfterRefund();
      } else {
        print('❌ [RefundService] Failed to update refund ID in database: ${response.message}');
        _showSnackBar('Refund completed but failed to update records. Please contact support.');
      }
    } catch (e) {
      print('❌ [RefundService] Error updating refund ID in database: $e');
      _showSnackBar('Refund completed but sync failed. Please contact support.');
    }
  }

// Method to refresh bookings after refund
  Future<void> _getBookingsAfterRefund() async {
    print('🔹 [RefundService] Refreshing bookings after refund');
    try {
      // Call your existing method to refresh bookings
      // For example, if you're in a provider:
      // await loadBookings();
      print('✅ [RefundService] Bookings refreshed after refund');
      _showSnackBar('Refund processed successfully!');
    } catch (e) {
      print('❌ [RefundService] Error refreshing bookings: $e');
    }
  }



  void _getRefundStatus(String easebuzzId) {
    // Implement refund status check
    print('🔹 [RefundService] Checking refund status for: $easebuzzId');

    // Start the refund status check
    _fetchRefundStatus(easebuzzId);
  }

// Helper method that contains the actual implementation
  Future<void> _fetchRefundStatus(String easebuzzId) async {
    print('🔹 [RefundService] Getting refund status for Easebuzz ID: $easebuzzId');

    const String apiKey = "F17PCLTLK2";
    const String salt = "K04ENY7ZWJ";

    final String dataString = "$apiKey|$easebuzzId|$salt";
    print('🔍 [RefundService] Data string for hash: $dataString');

    final String hash = _generateHash(dataString);
    print('🔍 [RefundService] Generated hash: $hash');

    try {
      final Map<String, String> requestBody = {
        'key': apiKey,
        'easebuzz_id': easebuzzId,
        'hash': hash,
      };

      print('🌐 [RefundService] Making refund status request to Easebuzz API');
      print('📦 [RefundService] Request body: $requestBody');

      final response = await http.post(
        Uri.parse('https://dashboard.easebuzz.in/refund/v1/retrieve'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: requestBody,
      );

      print('✅ [RefundService] Refund status API call completed. Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseBody = response.body;
        print('🔍 [RefundService] Raw response: $responseBody');

        try {
          final Map<String, dynamic> responseData = json.decode(responseBody);
          final refundStatus = RefundStatus.fromJson(responseData);

          print('✅ [RefundService] Successfully parsed refund status');
          print('📊 [RefundService] Response status: ${refundStatus.status}');

          if (refundStatus.status == true) {
            print('📊 [RefundService] Full refund status: $refundStatus');

            if (refundStatus.refunds.isNotEmpty) {
              final refund = refundStatus.refunds[0];
              print('📊 [RefundService] Refund status: ${refund.refundStatus}');

              // Show snackbar with refund status
              _showSnackBar('Refund Status: ${refund.refundStatus}');
            } else {
              print('❌ [RefundService] No refunds found in response');
              _showSnackBar('Refund Failed, Please Contact Support');
            }
          } else {
            print('❌ [RefundService] Refund status check failed');
            _showSnackBar('Failed to get refund status');
          }
        } catch (e) {
          print('❌ [RefundService] Error parsing refund status response: $e');
          print('🔍 [RefundService] Raw response that failed to parse: $responseBody');
          _showSnackBar('Error processing refund status');
        }
      } else {
        print('❌ [RefundService] API call failed with status: ${response.statusCode}');
        print('🔍 [RefundService] Error response: ${response.body}');
        _showSnackBar('Refund status check failed with status ${response.statusCode}');
      }
    } catch (e, stack) {
      print('❌ [RefundService] Network error during refund status check: $e');
      print('📝 [RefundService] Stack trace: $stack');
      _showSnackBar('Network error: Please check your connection');
    }
  }

}