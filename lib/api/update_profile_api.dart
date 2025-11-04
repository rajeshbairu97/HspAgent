// API Service Class
import '../models/update_profile_response.dart';
import '../screens/profile/user_profile_screen.dart';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/doctor.dart';

class UserProfileApi {
  final Dio _dio = Dio(
    BaseOptions(baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/'),
  );

  Future<UpdateProfileResponse> updateProfileDetails(UpdateProfile updateProfile, int userId) async {
    print('🔹 [UserProfileApi] Starting API call → UpdateUserDetails.php');
    print('📝 [UserProfileApi] Request data:');
    print('   - UserId: $userId');
    print('   - RegNo: ${updateProfile.regNo}');
    print('   - Username: ${updateProfile.patientName}');
    print('   - MobileNumber: ${updateProfile.mobileNumber}');
    print('   - Gender: ${updateProfile.gender}');
    print('   - Place: ${updateProfile.place}');
    print('   - Age: ${updateProfile.age}');
    print('   - HouseName: ${updateProfile.houseName}');

    try {
      final response = await _dio.post(
        'UpdateUserDetails.php',
        data: FormData.fromMap({
          'UserId': userId,
          'RegNo': updateProfile.regNo,
          'Username': updateProfile.patientName,
          'MobileNumber': updateProfile.mobileNumber,
          'Gender': updateProfile.gender,
          'Place': updateProfile.place,
          'Age': updateProfile.age,
          'HouseName': updateProfile.houseName,
        }),
      );

      print('✅ [UserProfileApi] API call completed. Status: ${response.statusCode}');
      print('📦 [UserProfileApi] Raw Response: ${response.data.toString()}');

      dynamic data = response.data;

      // Handle BOM/UTF-8 issues
      if (data is String) {
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        data = jsonDecode(data);
      }

      final updateResponse = UpdateProfileResponse.fromJson(data);

      print('📊 [UserProfileApi] Parsed response:');
      print('   - Code: ${updateResponse.code}');
      print('   - Message: ${updateResponse.message}');
      print('   - UserId: ${updateResponse.userId}');
      print('   - Username: ${updateResponse.patientName}');

      return updateResponse;

    } catch (e, stack) {
      print('❌ [UserProfileApi] Error updating profile: $e');
      print(stack);
      return UpdateProfileResponse(
        code: 195,
        message: 'Network error: $e',
      );
    }
  }
}

// Updated _updateProfileDetails function in your screen
