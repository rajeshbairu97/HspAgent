import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/book_token_response.dart';

class BookingApi {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/', // Replace with your API base URL
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  Future<BookTokenResponse> insertPatientBookingDetails({
    required int userId,
    required int hospitalId,
    required int shiftId,
    required int doctorId,
    required String registrationNo,
    required String patientId,
    required String patientName,
    required String mobileNumber,
    required int gender,
    required String age,
    required String houseName,
    required String place,
    required int tokenNo,
    required int tokenId,
    required int tokenVersion,
    required String opDate,
    required String opTime,
    required String followUpDate,
    required String visitType,
    required String transactionId,
    required String amount,
  }) async {
    print('🔹 [BookingApi] Starting API call → CheckTokenandBook.php');
    print('📦 [BookingApi] Sending Data to CheckTokenandBook.php:');
    print('┌─────────────────────────────────────────────────────');
    print('│ UserId: $userId');
    print('│ HospitalId: $hospitalId');
    print('│ ShiftId: $shiftId');
    print('│ DoctorId: $doctorId');
    print('│ RegistrationNo: $registrationNo');
    print('│ PatientId: $patientId');
    print('│ PatientName: $patientName');
    print('│ MobileNumber: $mobileNumber');
    print('│ Gender: $gender');
    print('│ Age: $age');
    print('│ HouseName: $houseName');
    print('│ Place: $place');
    print('│ TokenNo: $tokenNo');
    print('│ TokenId: $tokenId');
    print('│ TokenVersion: $tokenVersion');
    print('│ OPDate: $opDate');
    print('│ OPTime: $opTime');
    print('│ FollowUpDate: $followUpDate');
    print('│ VisitType: $visitType');
    print('│ TransactionId: $transactionId');
    print('│ Amount: $amount');
    print('└─────────────────────────────────────────────────────');

    try {
      final response = await _dio.post(
        'CheckTokenandBook.php',
        data: FormData.fromMap({
          "UserId": userId,
          "HospitalId": hospitalId,
          "ShiftId": shiftId,
          "DoctorId": doctorId,
          "RegistrationNo": registrationNo,
          "PatientId": patientId,
          "PatientName": patientName,
          "MobileNumber": mobileNumber,
          "Gender": gender,
          "Age": age,
          "HouseName": houseName,
          "Place": place,
          "TokenNo": tokenNo.toString(), // Convert int → string
          "TokenId": tokenId,
          "TokenVersion": tokenVersion,
          "OPDate": opDate,
          "OPTime": opTime,
          "FollowUpDate": followUpDate,
          "VisitType": visitType,
          "TransactionId": transactionId,
          "Amount": amount,
        }),
      );

      print('✅ [BookingApi] API call completed. Status: ${response.statusCode}');
      dynamic data = response.data;

      // Handle BOM/UTF-8 issues
      if (data is String) {
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        data = jsonDecode(data);
      }

      if (data['code'] != null) {
        print('📦 [BookingApi] Response Data: $data');
        return BookTokenResponse.fromJson(data);
      } else {
        print('⚠️ [BookingApi] Unexpected response format');
        return BookTokenResponse(code: 195, message: 'Server Error');
      }
    } catch (e, stack) {
      print('❌ [BookingApi] Error inserting booking details: $e');
      print(stack);
      return BookTokenResponse(code: 195, message: e.toString());
    }
  }


  // --- Block Token API ---
  Future<dynamic> blockToken({
    required int tokenId,
    required int tokenVersion,
    required String transactionId,
    required String easePayId,
    required String merchantRefundId,
    required String amount,
  }) async {
    print('🔹 [BookingApi] Starting API call → BlockToken.php');
    print('📦 [BookingApi] Sending Data:');
    print('  TokenId: $tokenId');
    print('  TokenVersion: $tokenVersion');
    print('  TransactionId: $transactionId');
    print('  EasePayId: $easePayId');
    print('  MerchantRefundId: $merchantRefundId');
    print('  Amount: $amount');

    try {
      final response = await _dio.post(
        'BlockToken.php',
        data: FormData.fromMap({
          'TokenId': tokenId,
          'TokenVersion': tokenVersion,
          'TransactionId': transactionId,
          'EasePayId': easePayId,
          'MerchantRefundId': merchantRefundId,
          'Amount': amount,
        }),
      );

      print('✅ [BookingApi] API call completed. Status: ${response.statusCode}');
      print('📦 [BookingApi] Raw Response: ${response.data.toString()}');

      dynamic data = response.data;

      // Handle BOM/UTF-8 issues (sometimes PHP adds BOM bytes)
      if (data is String) {
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        data = jsonDecode(data);
      }

      print('🔍 [BookingApi] Parsed Response:');
      print('  Code: ${data['code']}');
      print('  Message: ${data['message']}');
      if (data['BookingId'] != null) {
        print('  BookingId: ${data['BookingId']}');
      }

      return data;

    } catch (e, stack) {
      print('❌ [BookingApi] Error in blockToken: $e');
      print(stack);

      // Return error response in the same format as success
      return {
        "code": 195,
        "message": "Network Error: ${e.toString()}",
        "BookingId": ""
      };
    }
  }

  // --- Update Failed Transactions API ---
  Future<Map<String, dynamic>> updatePaymentFailed({
    required int tokenId,
    required String remarks,
  }) async {
    try {
      final response = await _dio.post(
        'updateFailedTransactions.php',
        data: FormData.fromMap({
          'TokenId': tokenId,
          'Remarks': remarks,
        }),
      );

      if (response.statusCode == 200) {
        return response.data;
      } else {
        return {"code": 195, "message": "Server Error"};
      }
    } catch (e) {
      return {"code": 195, "message": e.toString()};
    }
  }
}



