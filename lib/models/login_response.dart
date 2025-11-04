class LoginResponse {
  final int code;
  final String error;
  final String message;
  final String username;
  final String mobileNumber;
  final String houseName;
  final String place;
  final int gender;
  final int age;
  final int userId;
  final String status;
  final String regNo;
  final String image;

  LoginResponse({
    required this.code,
    required this.error,
    required this.message,
    required this.username,
    required this.mobileNumber,
    required this.houseName,
    required this.place,
    required this.gender,
    required this.age,
    required this.userId,
    required this.status,
    required this.regNo,
    required this.image,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      code: json['code'] ?? 195,
      error: json['error']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      mobileNumber: json['MobileNumber']?.toString() ?? '',
      houseName: json['HouseName']?.toString() ?? '',
      place: json['Place']?.toString() ?? '',
      gender: _parseInt(json['Gender']),
      age: _parseInt(json['Age']),
      userId: _parseInt(json['userId']),
      status: json['status']?.toString() ?? '',
      regNo: json['RegNo']?.toString() ?? '',
      image: json['Image']?.toString() ?? '',
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return -1;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? -1;
    return -1;
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'error': error,
      'message': message,
      'username': username,
      'MobileNumber': mobileNumber,
      'HouseName': houseName,
      'Place': place,
      'Gender': gender,
      'Age': age,
      'userId': userId,
      'status': status,
      'RegNo': regNo,
      'Image': image,
    };
  }
}