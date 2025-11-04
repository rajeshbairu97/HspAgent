// api/booking_history_api.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/block_token_response.dart';
import '../models/booking_history_model.dart';
import '../models/cancel_token_response.dart';

class BookingHistoryApi {
  final Dio _dio = Dio(
    BaseOptions(baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/'),
  );

  // Get user bookings history
  Future<BookingHistoryResponse> getBookingsHistory(int userId) async {
    // print('🔹 [BookingHistoryApi] Getting bookings history for user: $userId');
    // print('📝 [BookingHistoryApi] Request URL: ${_dio.options.baseUrl}getUserBookings.php');
    // print('📝 [BookingHistoryApi] Request payload: {"UserId": $userId}');

    try {
      final response = await _dio.post(
        'getUserBookings.php',
        data: FormData.fromMap({'UserId': userId}),
      );

      print('✅ [BookingHistoryApi] API call completed. Status: ${response.statusCode}');
      // print('📝 [BookingHistoryApi] Response headers: ${response.headers}');

      dynamic data = response.data;
      // print('🔍 [BookingHistoryApi] Raw response type: ${data.runtimeType}');
      // print('🔍 [BookingHistoryApi] Raw response data: $data');

      // Handle BOM/UTF-8 issues
      if (data is String) {
        // print('🔧 [BookingHistoryApi] Response is String, processing...');
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        // print('🔧 [BookingHistoryApi] After BOM removal: $data');
        data = jsonDecode(data);
        print('🔧 [BookingHistoryApi] After JSON decode type: ${data.runtimeType}');
      }

      print('🔍 [BookingHistoryApi] Final data to parse: $data');
      // print('🔍 [BookingHistoryApi] Final data type: ${data.runtimeType}');
      // print('🔍 [BookingHistoryApi] Data keys: ${data is Map ? data.keys.toList() : 'Not a Map'}');

      final BookingHistoryResponse parsedResponse = BookingHistoryResponse.fromJson(data);

      print('✅ [BookingHistoryApi] Successfully parsed BookingHistoryResponse');
      print('📊 [BookingHistoryApi] Response code: ${parsedResponse.code}');
      print('📊 [BookingHistoryApi] Number of bookings: ${parsedResponse.bookingsList.length}');

      if (parsedResponse.bookingsList.isNotEmpty) {
        print('📋 [BookingHistoryApi] First booking sample:');
        final firstBooking = parsedResponse.bookingsList.first;
        print('   - Booking ID: ${firstBooking.bookingId}');
        print('   - Patient: ${firstBooking.patientName}');
        print('   - Doctor: ${firstBooking.doctorName}');
        print('   - Status: ${firstBooking.isCancelled}');
      }

      return parsedResponse;

    } catch (e, stack) {
      print('❌ [BookingHistoryApi] Error fetching bookings history: $e');
      print('🔍 [BookingHistoryApi] Error type: ${e.runtimeType}');
      print('📝 [BookingHistoryApi] Stack trace: $stack');
      print('🔄 [BookingHistoryApi] Returning fallback response with code 195');
      return BookingHistoryResponse(code: 195, bookingsList: []);
    }
  }

  // Cancel token
  Future<CancelTokenResponse> cancelToken(int bookingId, int cancelledBy) async {
    print('🔹 [BookingHistoryApi] Cancelling token - BookingId: $bookingId, CancelledBy: $cancelledBy');
    print('📝 [BookingHistoryApi] Request URL: ${_dio.options.baseUrl}CancelToken.php');
    print('📝 [BookingHistoryApi] Request payload: {"BookingId": $bookingId, "CancelledBy": $cancelledBy}');

    try {
      final response = await _dio.post(
        'CancelToken.php',
        data: FormData.fromMap({
          'BookingId': bookingId,
          'CancelledBy': cancelledBy,
        }),
      );

      print('✅ [BookingHistoryApi] Cancel token API completed. Status: ${response.statusCode}');
      print('📝 [BookingHistoryApi] Response headers: ${response.headers}');

      dynamic data = response.data;
      print('🔍 [BookingHistoryApi] Raw cancel response type: ${data.runtimeType}');
      print('🔍 [BookingHistoryApi] Raw cancel response data: $data');

      // Handle BOM/UTF-8 issues
      if (data is String) {
        print('🔧 [BookingHistoryApi] Cancel response is String, processing...');
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        print('🔧 [BookingHistoryApi] After BOM removal: $data');
        data = jsonDecode(data);
        print('🔧 [BookingHistoryApi] After JSON decode type: ${data.runtimeType}');
      }

      print('🔍 [BookingHistoryApi] Final cancel data to parse: $data');
      print('🔍 [BookingHistoryApi] Final cancel data type: ${data.runtimeType}');

      if (data is Map) {
        print('🔍 [BookingHistoryApi] Cancel data keys: ${data.keys.toList()}');
        print('🔍 [BookingHistoryApi] Cancel response code: ${data['code']} (type: ${data['code']?.runtimeType})');
        print('🔍 [BookingHistoryApi] Cancel response message: ${data['message']}');

        if (data['TransactionDetails'] != null) {
          print('🔍 [BookingHistoryApi] TransactionDetails type: ${data['TransactionDetails'].runtimeType}');
          if (data['TransactionDetails'] is List) {
            print('🔍 [BookingHistoryApi] TransactionDetails length: ${data['TransactionDetails'].length}');
            if (data['TransactionDetails'].isNotEmpty) {
              print('🔍 [BookingHistoryApi] First TransactionDetails item: ${data['TransactionDetails'].first}');
            }
          }
        }
      }

      final CancelTokenResponse parsedResponse = CancelTokenResponse.fromJson(data);

      print('✅ [BookingHistoryApi] Successfully parsed CancelTokenResponse');
      print('📊 [BookingHistoryApi] Cancel response code: ${parsedResponse.code}');
      print('📊 [BookingHistoryApi] Cancel response message: ${parsedResponse.message}');
      print('📊 [BookingHistoryApi] Transaction details count: ${parsedResponse.transactionDetails.length}');

      if (parsedResponse.transactionDetails.isNotEmpty) {
        print('📋 [BookingHistoryApi] First transaction detail:');
        final firstDetail = parsedResponse.transactionDetails.first;
        print('   - Booking ID: ${firstDetail.bookingId}');
        print('   - Patient: ${firstDetail.patientName}');
        print('   - Payment ID: ${firstDetail.paymentId}');
        print('   - Amount: ${firstDetail.amount}');
      }

      return parsedResponse;

    } catch (e, stack) {
      print('❌ [BookingHistoryApi] Error cancelling token: $e');
      print('🔍 [BookingHistoryApi] Error type: ${e.runtimeType}');
      print('📝 [BookingHistoryApi] Stack trace: $stack');
      print('🔄 [BookingHistoryApi] Returning fallback CancelTokenResponse with code 195');
      return CancelTokenResponse(code: 195, message: 'Network error: $e', transactionDetails: []);
    }
  }

  // Update refund ID
  Future<BlockTokenResponse> updateRefundId(int paymentId, String refundId) async {
    print('🔹 [BookingHistoryApi] Updating refund ID - PaymentId: $paymentId, RefundId: $refundId');
    print('📝 [BookingHistoryApi] Request URL: ${_dio.options.baseUrl}update_refundId.php');
    print('📝 [BookingHistoryApi] Request payload: {"payment_id": $paymentId, "RefundId": "$refundId"}');

    try {
      final response = await _dio.post(
        'update_refundId.php',
        data: FormData.fromMap({
          'payment_id': paymentId,
          'RefundId': refundId,
        }),
      );

      print('✅ [BookingHistoryApi] Update refund ID completed. Status: ${response.statusCode}');
      print('📝 [BookingHistoryApi] Response headers: ${response.headers}');

      dynamic data = response.data;
      print('🔍 [BookingHistoryApi] Raw refund update response type: ${data.runtimeType}');
      print('🔍 [BookingHistoryApi] Raw refund update response data: $data');

      // Handle BOM/UTF-8 issues
      if (data is String) {
        print('🔧 [BookingHistoryApi] Refund update response is String, processing...');
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        print('🔧 [BookingHistoryApi] After BOM removal: $data');
        data = jsonDecode(data);
        print('🔧 [BookingHistoryApi] After JSON decode type: ${data.runtimeType}');
      }

      print('🔍 [BookingHistoryApi] Final refund update data to parse: $data');
      print('🔍 [BookingHistoryApi] Final refund update data type: ${data.runtimeType}');

      if (data is Map) {
        print('🔍 [BookingHistoryApi] Refund update data keys: ${data.keys.toList()}');
        print('🔍 [BookingHistoryApi] Refund update code: ${data['code']} (type: ${data['code']?.runtimeType})');
        print('🔍 [BookingHistoryApi] Refund update message: ${data['message']}');
        print('🔍 [BookingHistoryApi] Refund update bookingId: ${data['bookingId']} (type: ${data['bookingId']?.runtimeType})');
      }

      final BlockTokenResponse parsedResponse = BlockTokenResponse.fromJson(data);

      print('✅ [BookingHistoryApi] Successfully parsed BlockTokenResponse');
      print('📊 [BookingHistoryApi] Refund update code: ${parsedResponse.code}');
      print('📊 [BookingHistoryApi] Refund update message: ${parsedResponse.message}');
      print('📊 [BookingHistoryApi] Refund update bookingId: ${parsedResponse.bookingId}');

      return parsedResponse;

    } catch (e, stack) {
      print('❌ [BookingHistoryApi] Error updating refund ID: $e');
      print('🔍 [BookingHistoryApi] Error type: ${e.runtimeType}');
      print('📝 [BookingHistoryApi] Stack trace: $stack');
      print('🔄 [BookingHistoryApi] Returning fallback BlockTokenResponse with code 195');
      return BlockTokenResponse(code: 195, message: 'Network error: $e', bookingId: "0");
    }
  }

  // Utility method to log detailed request info
  void _logRequestDetails(String endpoint, Map<String, dynamic> payload) {
    print('🌐 [BookingHistoryApi] Making request to: ${_dio.options.baseUrl}$endpoint');
    print('📦 [BookingHistoryApi] Request payload: $payload');
    print('⏰ [BookingHistoryApi] Request time: ${DateTime.now()}');
  }

  // Utility method to log detailed response info
  void _logResponseDetails(int statusCode, Map<String, dynamic> headers, dynamic data) {
    print('📨 [BookingHistoryApi] Response status: $statusCode');
    print('📋 [BookingHistoryApi] Response headers: $headers');
    print('📄 [BookingHistoryApi] Response data type: ${data.runtimeType}');
    print('📄 [BookingHistoryApi] Response data length: ${data is String ? data.length : 'N/A'}');
  }
}