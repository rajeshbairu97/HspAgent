import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:tchapp/screens/register_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '../models/login_response.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  int _apiRetryCount = 0;

  // Mimic SharedPreferences data (like LoginData in Kotlin)
  bool isUserLoggedIn = false;
  int userRole = 0;

  // Dio instance with logging
  final Dio _dio = Dio()
    ..options.baseUrl = "http://saycure.bluefoxsystems.biz/tchAPI/"
    ..interceptors.add(LogInterceptor(
      request: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));


  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        height: screenHeight, // full screen height
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF009869), Color(0xFF009869)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: screenHeight, // make content fill screen
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 50),
                    Image.asset(
                      'assets/images/tch_logo_1.png',
                      height: 160,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'തലശ്ശേരി കോ-ഓപ്പറേറ്റീവ് ഹോസ്പിറ്റൽ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Login",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _userNameController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person),
                        hintText: "UserName",
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.phone),
                        hintText: "Mobile Number",
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: _checkLoginDetails,
                      child: const Text(
                        "Login",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                    const Spacer(), // pushes Register row to bottom
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? ", style: TextStyle(color: Colors.white)),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const RegisterScreen()),
                            );
                          },
                          child: const Text(
                            "Register here",
                            style: TextStyle(
                              color: Colors.yellow,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }


  void _checkLoginDetails() {
    final userName = _userNameController.text.trim();
    final password = _passwordController.text.trim();

    if (userName.isEmpty || password.isEmpty) {
      _showToast("Please enter username and mobile number");
      return;
    }

    setState(() => _isLoading = true);

    Future.delayed(const Duration(milliseconds: 500), () {
      _postUserNameAndPassword(userName, password);
    });
  }

  void _postUserNameAndPassword(String userName, String password) async {
    final today = DateFormat('ddMM').format(DateTime.now());
    final adminUserName = "admin@tch";
    final adminPassword = "${today}123456";
    final doctorUserName = "doctor@tch";
    final doctorPassword = "${today}67890";

    // ✅ Check admin/doctor credentials first
    if (userName == adminUserName && password == adminPassword) {
      _loginSuccess(role: 2, message: "Admin Login Successful");
      return;
    } else if (userName == doctorUserName && password == doctorPassword) {
      _loginSuccess(role: 3, message: "Doctor Login Successful");
      return;
    } else if (userName == "rajesh" && password == "7655978767") {
      _loginSuccess(role: 4, message: "Staff Login Successful");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final formData = FormData.fromMap({
        "username": userName,
        "MobileNo": password,
      });

      final response = await _dio.post(
        "saycureLogin.php",
        data: formData,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          responseType: ResponseType.plain,
        ),
      );

      print("🔍 Full API response: ${response.data}");

      // ✅ Handle unexpected characters and parse response
      LoginResponse loginResponse = _parseLoginResponse(response.data);

      print("📦 Parsed Login Response:");
      print("  Code: ${loginResponse.code}");
      print("  Message: ${loginResponse.message}");
      print("  Username: ${loginResponse.username}");
      print("  Mobile: ${loginResponse.mobileNumber}");
      print("  UserId: ${loginResponse.userId}");
      print("  Status: ${loginResponse.status}");

      // ✅ Handle response codes
      switch (loginResponse.code) {
        case 200:
          _showToast("Login Successful");
          _handleSuccessfulLogin(loginResponse);
          break;
        case 201:
          _showToast("Duplicate Numbers Found");
          break;
        case 195:
          _retryAPICall();
          break;
        default:
          _showToast("Login Failed: ${loginResponse.message}");
      }

    } catch (e) {
      print("❌ Login API Error: $e");
      _showToast("Login API Error: ${e.toString()}");
    } finally {
      setState(() => _isLoading = false);
    }
  }

// ✅ PARSE LOGIN RESPONSE METHOD
  LoginResponse _parseLoginResponse(dynamic responseData) {
    try {
      String responseString = responseData.toString();

      print("📝 Raw response string: $responseString");

      // Handle BOM/UTF-8 issues and unexpected characters
      responseString = responseString.trim().replaceFirst(RegExp(r'^\uFEFF'), '');

      // Find JSON start
      final jsonStart = responseString.indexOf('{');
      if (jsonStart == -1) {
        throw Exception("No JSON found in response");
      }

      final jsonString = responseString.substring(jsonStart);
      print("🔧 Extracted JSON string: $jsonString");

      // Parse JSON
      final Map<String, dynamic> parsedJson = jsonDecode(jsonString);

      // Create LoginResponse object
      return LoginResponse.fromJson(parsedJson);

    } catch (e) {
      print("❌ Error parsing login response: $e");

      // Return default error response if parsing fails
      return LoginResponse(
        code: 195,
        error: "Parse Error: $e",
        message: "Failed to parse server response",
        username: "",
        mobileNumber: "",
        houseName: "",
        place: "",
        gender: -1,
        age: -1,
        userId: -1,
        status: "",
        regNo: "",
        image: "",
      );
    }
  }

// ✅ HANDLE SUCCESSFUL LOGIN
  void _handleSuccessfulLogin(LoginResponse response) {
    // Store user data in your state management or local storage
    print("🎉 Login successful for user: ${response.username}");
    print("👤 User ID: ${response.userId}");
    print("📱 Mobile: ${response.mobileNumber}");
    print("🏠 Address: ${response.houseName}, ${response.place}");

    // You can store this data in Provider, SharedPreferences, etc.
    _storeUserData(response);

    // Navigate to appropriate screen based on user role/type
    _loginSuccess(role: 1, userData: response);
  }

// ✅ STORE USER DATA (Example using SharedPreferences)
  void _storeUserData(LoginResponse response) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt('userId', response.userId);
      await prefs.setString('username', response.username);
      await prefs.setString('mobileNumber', response.mobileNumber);
      await prefs.setString('houseName', response.houseName);
      await prefs.setString('place', response.place);
      await prefs.setInt('gender', response.gender);
      await prefs.setInt('age', response.age);
      await prefs.setString('status', response.status);
      await prefs.setString('regNo', response.regNo);
      await prefs.setString('image', response.image);

      print("💾 User data stored successfully");
    } catch (e) {
      print("❌ Error storing user data: $e");
    }
  }

// ✅ UPDATE YOUR _loginSuccess METHOD TO ACCEPT USER DATA
  Future<void> _loginSuccess({required int role, String message = "", LoginResponse? userData}) async {
    print("🚀 Login success - Role: $role, Message: $message");

    if (userData != null) {
      print("📋 User data received:");
      print("  UserId: ${userData.userId}");
      print("  Name: ${userData.username}");
      print("  Mobile: ${userData.mobileNumber}");
    }

    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isLoggedIn',true);
    prefs.setInt('userRole',role);

    // Navigate to appropriate screen based on role
    switch (role) {
      case 1: // Regular user
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 2: // Admin
        Navigator.pushReplacementNamed(context, '/admin');
        break;
      case 3: // Doctor
        Navigator.pushReplacementNamed(context, '/doctor');
        break;
      case 4: // Staff
        Navigator.pushReplacementNamed(context, '/staff');
        break;
    }

    if (message.isNotEmpty) {
      _showToast(message);
    }
  }

  void _postUserNameAndPasswordOld(String userName, String password) async {
    final today = DateFormat('ddMM').format(DateTime.now());
    final adminUserName = "admin@tch";
    final adminPassword = "${today}123456";
    final doctorUserName = "doctor@tch";
    final doctorPassword = "${today}67890";

    if (userName == adminUserName && password == adminPassword) {
      _loginSuccess(role: 2, message: "Admin Login Successful");
    } else if (userName == doctorUserName && password == doctorPassword) {
      _loginSuccess(role: 3, message: "Doctor Login Successful");
    } else if (userName == "rajesh" && password == "7655978767") {
      _loginSuccess(role: 4, message: "Staff Login Successful");
    } else {
      try {
        final formData = FormData.fromMap({
          "username": userName,
          "MobileNo": password,
        });

        final response = await _dio.post(
          "saycureLogin.php",
          data: formData,
          options: Options(
            contentType: Headers.formUrlEncodedContentType, // important
            responseType: ResponseType.plain,
          ),
        );

        print("Full API response: ${response.data}");

        // Handle unexpected characters
        final jsonStart = response.data.indexOf('{');
        final jsonString =
        jsonStart != -1 ? response.data.substring(jsonStart) : response.data;

        final Map<String, dynamic> parsed = jsonString.isNotEmpty
            ? Map<String, dynamic>.from(jsonDecode(jsonString))
            : {};

        print("Parsed JSON: $parsed");

        final code = parsed['code'] ?? 195;

        switch (code) {
          case 200:
            _showToast("Login Successful");
            _loginSuccess(role: 1);
            break;
          case 201:
            _showToast("Duplicate Numbers Found");
            break;
          case 195:
            _retryAPICall();
            break;
          default:
            _showToast("Login Failed");
        }
      } catch (e) {
        print("Login API Error: $e");
        _showToast("Login API Error: $e");
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _retryAPICall() {
    if (_apiRetryCount <= 3) {
      _apiRetryCount++;
      _showToast("Retrying... ($_apiRetryCount)");
      _checkLoginDetails();
    } else {
      _showToast("Server is taking longer time");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loginSuccessOld({required int role, String? message}) async {
    setState(() {
      _isLoading = false;
      isUserLoggedIn = true;
      userRole = role;
    });

    // 🔹 Save login state and role to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setInt('userRole', role);

    if (message != null) _showToast(message);

    // 🔹 Navigate based on role
    switch (role) {
      case 2:
        _navigateTo("AdminHome");
        break;
      case 3:
        _navigateTo("DoctorHome");
        break;
      case 4:
        _navigateTo("AllBookings");
        break;
      default:
        _navigateTo("Home");
    }
  }


  void _navigateTo(String screenName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Navigate to $screenName")),
    );

    if (screenName == "Home") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
