import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/shift_details.dart';

class DoctorShiftApi {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<List<ShiftDetails>> getDoctorShiftDetails(int doctorId) async {
    print('📡 [API] Calling getDoctorShiftDetails for DoctorId=$doctorId');

    try {
      final response = await _dio.post(
        'getDoctorsShift.php',
        data: FormData.fromMap({'DoctorId': doctorId}),
      );

      print('✅ [API] Response received (status: ${response.statusCode})');

      dynamic data = response.data;

      // Handle UTF-8 BOM or string responses
      if (data is String) {
        data = jsonDecode(data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), ''));
      }

      print('📦 [API] Raw JSON: $data');

      if (data['code'] == 200) {
        final List<dynamic> list = data['ShiftDetailsList'] ?? [];
        final shifts =
        list.map((json) => ShiftDetails.fromJson(json)).toList();
        print('✅ [API] Parsed ${shifts.length} shift(s)');
        return shifts;
      } else {
        print('⚠️ [API] Invalid code: ${data['code']}');
        return [];
      }
    } catch (e, stack) {
      print('❌ [API] Error fetching shifts: $e');
      print(stack);
      return [];
    }
  }
}
