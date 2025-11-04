import 'package:flutter/material.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF004AAD), // Replace with your primary color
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
}
