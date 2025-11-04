import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/patient_models.dart';

class GetPatientsApi {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<GetPatientsDetailsListResponse> getPatientDetailsList(String mobile) async {
    print('📡 [API] Calling getPatientDetailsList for Mobile=$mobile');

    try {
      final response = await _dio.post(
        'getPatientDetails.php',
        data: FormData.fromMap({'MobileNumber': mobile}),
      );

      print('✅ [API] Response received (status: ${response.statusCode})');

      dynamic data = response.data;

      // Handle UTF-8 BOM or string responses
      if (data is String) {
        data = jsonDecode(data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), ''));
      }

      print('📦 [API] Raw JSON: $data');

      if (data['code'] == 200 || data['code'] == 195) {
        final List<dynamic> list = data['PatientDetaislList'] ?? [];
        final patients = list.map((json) => Patient.fromJson(json)).toList();

        print('✅ [API] Parsed ${patients.length} patient(s)');

        return GetPatientsDetailsListResponse(
          code: data['code'] ?? 195,
          patientDetailsList: patients,
        );
      } else {
        print('⚠️ [API] Invalid code: ${data['code']}');
        return GetPatientsDetailsListResponse();
      }
    } catch (e, stack) {
      print('❌ [API] Error fetching patient details: $e');
      print(stack);
      return GetPatientsDetailsListResponse();
    }
  }
}
