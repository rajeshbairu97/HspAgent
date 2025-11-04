import 'dart:convert';
import 'package:dio/dio.dart';

import '../models/followup_response.dart';

class FollowUpApi {
  final Dio _dio = Dio(
    BaseOptions(baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/'),
  );

  Future<FollowUpResponse> getFollowUpDate({
    required String regNo,
    required int doctorId,
    required String selectedDate,
    required String doctorsFollowUpLimit,
  }) async {
    print('🔹 [FollowUpApi] Starting API call → getFollowUpDate.php');
    print('📋 RegNo: $regNo, DoctorId: $doctorId, SelectedDate: $selectedDate, Limit: $doctorsFollowUpLimit');

    try {
      final response = await _dio.post(
        'getFollowUpDate.php',
        data: FormData.fromMap({
          'RegNo': regNo,
          'DoctorId': doctorId,
          'SelectedDate': selectedDate,
          'DoctorsFolloUpLimit': doctorsFollowUpLimit,
        }),
      );

      print('✅ [FollowUpApi] Status: ${response.statusCode}');
      print('📦 [FollowUpApi] Raw Response: ${response.data.toString()}');

      dynamic data = response.data;

      // Handle BOM/UTF-8 issues
      if (data is String) {
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        data = jsonDecode(data);
      }

      return FollowUpResponse.fromJson(data);
    } catch (e, stack) {
      print('❌ [FollowUpApi] Error: $e');
      print(stack);
      return FollowUpResponse(
        code: 195,
        message: e.toString(),
        followupDate: '',
        lastVisit: '',
      );
    }
  }
}


