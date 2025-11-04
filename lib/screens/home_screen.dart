import 'package:flutter/material.dart';
import 'package:tchapp/screens/health_plan_moduel/about_us_screen.dart';
import 'package:tchapp/screens/health_plan_moduel/call_booking_screen.dart';
import 'package:tchapp/screens/health_plan_moduel/enquiry_screen.dart';
import 'package:tchapp/screens/health_plan_moduel/service_request_screen.dart';
import 'package:tchapp/screens/profile/profile_screen.dart';
import 'package:tchapp/screens/reports_module/bills_screen.dart';
import 'package:tchapp/screens/reports_module/emr_screen.dart';
import 'package:tchapp/screens/reports_module/lab_reports_screen.dart';

import 'appointment/base_appointment_screen.dart';
import 'booking_history/booking_history_screen.dart';
import 'health_plan_moduel/departments_screen.dart';
import 'health_plan_moduel/facilities_screen.dart';
import 'health_plan_moduel/health_plans_screen.dart';
import 'health_plan_moduel/insurance_screen.dart';
import 'health_plan_moduel/news_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _navigate(BuildContext context, String routeName) {
    if (routeName == "BookAppointment") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BaseAppointmentScreen()),
      );
      return;
    }

    if (routeName == "BookingHistory") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BookingHistoryScreen()),
      );
      return;
    }

    if (routeName == "HealthPlans") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const HealthPlansScreen()),
      );
      return;
    }

    if (routeName == "Insurance") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const InsuranceScreen()),
      );
      return;
    }

    if (routeName == "Departments") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const DepartmentsScreen()),
      );
      return;
    }

    if (routeName == "Facilities") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const FacilitiesScreen()),
      );
      return;
    }

    if (routeName == "Enquiry") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const EnquiryScreen()),
      );
      return;
    }

    if (routeName == "News") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NewsScreen()),
      );
      return;
    }

    if (routeName == "OnCallBooking") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CallBookingScreen()),
      );
      return;
    }

    if (routeName == "AboutUs") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AboutUsScreen()),
      );
      return;
    }

    if (routeName == "ServiceRequest") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ServiceRequestScreen()),
      );
      return;
    }

    if (routeName == "LabReport") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LabReportsScreen()),
      );
      return;
    }

    if (routeName == "Bills") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BillsScreen()),
      );
      return;
    }

    if (routeName == "EMR") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const EMRScreen()),
      );
      return;
    }

    // Optional: show a snackbar for other routes
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Navigate to $routeName")),
    );
  }


  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {"label": "Book Appointment", "icon": Icons.calendar_today, "route": "BookAppointment"},
      {"label": "Booking History", "icon": Icons.history, "route": "BookingHistory"},
      {"label": "Bills", "icon": Icons.receipt_long, "route": "Bills"},
      {"label": "Lab Report", "icon": Icons.science, "route": "LabReport"},
      {"label": "EMR", "icon": Icons.health_and_safety, "route": "EMR"},
      {"label": "Health Plans", "icon": Icons.local_hospital, "route": "HealthPlans"},
      {"label": "Insurance", "icon": Icons.policy, "route": "Insurance"},
      {"label": "Departments", "icon": Icons.apartment, "route": "Departments"},
      {"label": "Facilities", "icon": Icons.home_work, "route": "Facilities"},
      {"label": "Enquiry", "icon": Icons.contact_support, "route": "Enquiry"},
      {"label": "News", "icon": Icons.article, "route": "News"},
      {"label": "On Call Booking", "icon": Icons.call, "route": "OnCallBooking"},
      {"label": "About Us", "icon": Icons.info, "route": "AboutUs"},
      {"label": "Service Request", "icon": Icons.miscellaneous_services, "route": "ServiceRequest"},
    ];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF009869),
        title: const Row(
          children: [
            CircleAvatar(
              backgroundImage: AssetImage('assets/images/tch_logo_1.png'),
              radius: 18,
            ),
            SizedBox(width: 12),
            Text(
              "TCH Booking",
              style: TextStyle(color: Colors.white, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white, size: 30),
            onPressed: () =>  Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF009869), Color(0xFF40b793)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Container(
          margin: const EdgeInsets.only(top: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: menuItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return GestureDetector(
                onTap: () => _navigate(context, item["route"]),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item["icon"], size: 48, color: const Color(0xFF009869)),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          item["label"],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
