import 'package:dio/dio.dart';
import '../models/login_response.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(baseUrl: "http://saycure.bluefoxsystems.biz/tchAPI/"),
  );

  Future<LoginResponse?> loginUser(String username, String mobileNo) async {
    try {
      final response = await _dio.post(
        "saycureLogin.php",
        data: {
          "username": username,
          "MobileNo": mobileNo,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      if (response.statusCode == 200) {
        return LoginResponse.fromJson(response.data);
      }
    } catch (e) {
      print("Login API error: $e");
    }
    return null;
  }
}
