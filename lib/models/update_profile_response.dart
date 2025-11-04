// Data Models
class UpdateProfile {
  final String regNo;
  final String patientName;
  final String mobileNumber;
  final int age;
  final String houseName;
  final String place;
  final int gender;

  UpdateProfile({
    required this.regNo,
    required this.patientName,
    required this.mobileNumber,
    required this.age,
    required this.houseName,
    required this.place,
    required this.gender,
  });

  Map<String, dynamic> toJson() {
    return {
      'RegNo': regNo,
      'PatientName': patientName,
      'MobileNumber': mobileNumber,
      'Age': age,
      'HouseName': houseName,
      'Place': place,
      'Gender': gender,
    };
  }
}

class UpdateProfileResponse {
  final int code;
  final String message;
  final String regNo;
  final int userId;
  final String patientName;
  final String mobileNumber;
  final String houseName;
  final String place;
  final int age;
  final int gender;

  UpdateProfileResponse({
    this.code = 195,
    this.message = "",
    this.regNo = "",
    this.userId = -1,
    this.patientName = "",
    this.mobileNumber = "",
    this.houseName = "",
    this.place = "",
    this.age = 0,
    this.gender = 0,
  });

  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) {
    print('🔍 [UpdateProfileResponse] Parsing JSON: $json');

    return UpdateProfileResponse(
      code: _parseInt(json['code']) ?? 195,
      message: _parseString(json['message']),
      regNo: _parseString(json['RegNo']),
      userId: _parseInt(json['UserId']) ?? -1,
      patientName: _parseString(json['Username']),
      mobileNumber: _parseString(json['MobileNumber']),
      houseName: _parseString(json['HouseName']),
      place: _parseString(json['Place']),
      age: _parseInt(json['Age']) ?? 0,
      gender: _parseInt(json['Gender']) ?? 0,
    );
  }

  // Safe integer parsing
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      print('🔧 [UpdateProfileResponse] Parsing "$value" to int: $parsed');
      return parsed;
    }
    if (value is double) {
      return value.toInt();
    }
    print('⚠️ [UpdateProfileResponse] Cannot parse $value (${value.runtimeType}) to int');
    return null;
  }

  // Safe string parsing
  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  @override
  String toString() {
    return 'UpdateProfileResponse{code: $code, message: $message, userId: $userId, patientName: $patientName, age: $age, gender: $gender}';
  }
}