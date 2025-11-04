import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/token_details.dart';

class TokenApi {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  /// Fetch available tokens
  Future<List<TokenDetails>> getTokenDetails(
      int shiftId, int doctorId, String date) async {
    print('📡 [API] Calling getTokenDetails for ShiftId=$shiftId, DoctorId=$doctorId, Date=$date');

    try {
      final response = await _dio.post(
        'getTokensAvailableNew.php',
        data: FormData.fromMap({
          'ShiftId': shiftId,
          'DoctorId': doctorId,
          'Date': date,
        }),
        options: Options(responseType: ResponseType.plain),
      );

      print('✅ [API] Response received');

      // Decode manually
      dynamic data = jsonDecode(response.data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), ''));

      print('📦 [API] Raw JSON: $data');

      if (data['code'] == 200) {
        final List<dynamic> list = data['TokenDetailsList'] ?? [];
        final tokens = list.map((json) => TokenDetails.fromJson(json)).toList();
        print('✅ [API] Parsed ${tokens.length} token(s)');
        return tokens;
      } else {
        print('⚠️ [API] Invalid code: ${data['code']}');
        return [];
      }
    } catch (e, stack) {
      print('❌ [API] Error fetching token details: $e');
      print(stack);
      return [];
    }
  }


  /// Fetch booked tokens
  Future<List<TokenDetails>> getBookedTokenDetails(
      int shiftId, int doctorId, String date) async {
    print('📡 [API] Calling getBookedTokenDetails for ShiftId=$shiftId, DoctorId=$doctorId, Date=$date');

    try {
      final response = await _dio.post(
        'getBookedTokens.php',
        data: FormData.fromMap({
          'ShiftId': shiftId,
          'DoctorId': doctorId,
          'Date': date,
        }),
      );

      print('✅ [API] Response received (status: ${response.statusCode})');

      dynamic data = response.data;

      // Handle string responses and BOM
      if (data is String) {
        data = jsonDecode(data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), ''));
      }

      print('📦 [API] Raw JSON: $data');

      if (data['code'] == 200) {
        final List<dynamic> list = data['TokenDetailsList'] ?? [];
        final tokens = list.map((json) => TokenDetails.fromJson(json)).toList();
        print('✅ [API] Parsed ${tokens.length} booked token(s)');
        return tokens;
      } else {
        print('⚠️ [API] Invalid code: ${data['code']}');
        return [];
      }
    } catch (e, stack) {
      print('❌ [API] Error fetching booked tokens: $e');
      print(stack);
      return [];
    }
  }
}
