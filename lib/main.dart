import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tchapp/providers/booking_history_provider.dart';
import 'package:tchapp/screens/home_screen.dart';
import 'package:tchapp/screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'providers/patient_provider.dart'; // import the provider

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PatientDetailsProvider()),
        ChangeNotifierProvider(create: (_) => BookingHistoryProvider()),
        // You can add more providers here if needed
      ],
      child: MaterialApp(
        title: 'TCHC App',
        theme: ThemeData(primarySwatch: Colors.blue),
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/adminHome': (context) => const PlaceholderScreen(title: 'Admin Home'),
          '/doctorHome': (context) => const PlaceholderScreen(title: 'Doctor Home'),
          '/bookings': (context) => const PlaceholderScreen(title: 'All Bookings'),
        },
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text(title)),
    );
  }
}











// import 'package:flutter/material.dart';
// import 'package:tchapp/screens/home_screen.dart';
// import 'package:tchapp/screens/login_screen.dart';
// import 'screens/splash_screen.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'TCHC App',
//       theme: ThemeData(primarySwatch: Colors.blue),
//       debugShowCheckedModeBanner: false,
//       initialRoute: '/',
//       routes: {
//         '/': (context) => const SplashScreen(),
//         '/login': (context) => const LoginScreen(),
//         '/home': (context) => const HomeScreen(),
//         '/adminHome': (context) => const PlaceholderScreen(title: 'Admin Home'),
//         '/doctorHome': (context) => const PlaceholderScreen(title: 'Doctor Home'),
//         '/bookings': (context) => const PlaceholderScreen(title: 'All Bookings'),
//       },
//     );
//   }
// }
//
// class PlaceholderScreen extends StatelessWidget {
//   final String title;
//   const PlaceholderScreen({required this.title, super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(title)),
//       body: Center(child: Text(title)),
//     );
//   }
// }
