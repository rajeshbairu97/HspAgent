import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String version = 'Loading...';

  @override
  void initState() {
    super.initState();
    _initSplash();
  }

  Future<void> _initSplash() async {
    await _loadVersion();
    await Future.delayed(const Duration(seconds: 1)); // optional delay
    await _checkForUpdate();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => version = 'App Version: ${info.version}');
  }

  Future<void> _checkForUpdate() async {
    try {
      final info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        Fluttertoast.showToast(msg: "Update available!");
        await InAppUpdate.performImmediateUpdate();
      } else {
        await _checkLoginStatus();
      }
    } catch (e) {
      print('Update check failed: $e');
      await _checkLoginStatus();
    }
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final userRole = prefs.getInt('userRole') ?? 0;

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    debugPrint("Login Status : $isLoggedIn");

    if (!isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      switch (userRole) {
        case 1:
          Navigator.pushReplacementNamed(context, '/home');
          break;
        case 2:
          Navigator.pushReplacementNamed(context, '/adminHome');
          break;
        case 3:
          Navigator.pushReplacementNamed(context, '/doctorHome');
          break;
        case 4:
          Navigator.pushReplacementNamed(context, '/bookings');
          break;
        default:
          Fluttertoast.showToast(msg: "Something went wrong");
          Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF009869), // Replace with your primary color
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 🔹 Top Section
              Column(
                children: [
                  const SizedBox(height: 100),

                  const Text(
                    "Welcome to",
                    style: TextStyle(
                      fontSize: 28,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    "Thalassery Co-op Hospital",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 60),

                  // 🔹 Hospital Logo
                  Image.asset(
                    "assets/images/tch_logo_1.png",
                    height: 160,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    "തലശ്ശേരി കോ-ഓപ്പറേറ്റീവ് ഹോസ്പിറ്റൽ",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              // 🔹 Bottom Section
              Column(
                children: [
                  const Text(
                    "TCH Booking",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'serif',
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Powered By BlueFox Systems \nKannur, Kerala, India",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFFB0BEC5),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    "Version : 0.0.0",
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Scaffold(
  //     backgroundColor: Colors.white,
  //     body: Center(
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           const FlutterLogo(size: 100),
  //           const SizedBox(height: 20),
  //           Text(
  //             version,
  //             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
  //           ),
  //           const SizedBox(height: 30),
  //           const CircularProgressIndicator(),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
