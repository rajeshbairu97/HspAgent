import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/doctor.dart';

class DoctorApi {
  final Dio _dio = Dio(
    BaseOptions(baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/'),
  );

  Future<List<Doctor>> getDoctorsByDate(String date) async {
    print('🔹 [DoctorApi] Starting API call → getDoctorsList_ByDate.php');
    print('📅 [DoctorApi] SelectedDate = $date');

    try {
      final response = await _dio.post(
        'getDoctorsList_ByDate.php',
        data: FormData.fromMap({'SelectedDate': date}),
      );

      print('✅ [DoctorApi] API call completed. Status: ${response.statusCode}');
      print('📦 [DoctorApi] Raw Response: ${response.data.toString()}');

      dynamic data = response.data;

      // Handle BOM/UTF-8 issues (sometimes PHP adds BOM bytes)
      if (data is String) {
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        data = jsonDecode(data);
      }

      if (data['code'] == 200) {
        final List<dynamic> list = data['DoctorsList'] ?? [];
        print('👨‍⚕️ [DoctorApi] Parsed ${list.length} doctors from API.');
        return list.map((json) => Doctor.fromJson(json)).toList();
      } else {
        print('⚠️ [DoctorApi] Unexpected API code: ${data['code']}');
        return [];
      }
    } catch (e, stack) {
      print('❌ [DoctorApi] Error fetching doctors: $e');
      print(stack);
      return [];
    }
  }
}
