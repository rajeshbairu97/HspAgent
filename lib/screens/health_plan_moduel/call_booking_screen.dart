import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CallBookingScreen extends StatefulWidget {
  const CallBookingScreen({Key? key}) : super(key: key);

  @override
  State<CallBookingScreen> createState() => _CallBookingScreenState();
}

class _CallBookingScreenState extends State<CallBookingScreen> {
  // Phone numbers data
  final List<PhoneNumber> _phoneNumbers = [
    PhoneNumber(
      number: '7594870003',
      displayNumber: '7594870003',
    ),
    PhoneNumber(
      number: '0490 2340800',
      displayNumber: '0490 2340800',
    ),
    PhoneNumber(
      number: '0490 2340000',
      displayNumber: '0490 2340000',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf5f5f5),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Call Booking',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, size: 32),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF009869),
              Color(0xFF40b793),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Call Icon
          Container(
            margin: const EdgeInsets.only(top: 80),
            child: Image.asset(
              'assets/images/ic_callbooking.png', // You'll need to add this asset
              width: 120,
              height: 120,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.phone_in_talk,
                  size: 120,
                  color: Color(0xFF009869),
                );
              },
            ),
          ),

          // Title
          Container(
            margin: const EdgeInsets.only(top: 36),
            child: const Text(
              'Call to book the appointment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),

          // Phone number cards
          Container(
            margin: const EdgeInsets.only(top: 24),
            child: Column(
              children: _phoneNumbers
                  .asMap()
                  .entries
                  .map((entry) => _buildPhoneCard(entry.value, entry.key))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneCard(PhoneNumber phoneNumber, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Card(
        elevation: 3,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              // Phone Icon
              Container(
                margin: const EdgeInsets.only(left: 16),
                child: const Icon(
                  Icons.phone,
                  size: 36,
                  color: Color(0xFF009869),
                ),
              ),

              // Phone Number
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(left: 12),
                  child: Text(
                    phoneNumber.displayNumber,
                    style: const TextStyle(
                      fontSize: 24,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              // Call Button
              Container(
                margin: const EdgeInsets.only(right: 12),
                child: ElevatedButton(
                  onPressed: () => _openDialer(phoneNumber.number),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF009869),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'Call Now',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openDialer(String phoneNumber) async {
    print('🔹 [CallBookingScreen] Opening dialer for: $phoneNumber');

    // Remove any spaces from the phone number
    final cleanedNumber = phoneNumber.replaceAll(' ', '');
    final url = 'tel:$cleanedNumber';

    try {
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
        print('✅ [CallBookingScreen] Dialer opened successfully');
      } else {
        print('❌ [CallBookingScreen] Could not launch dialer');
        _showSnackBar('Could not open dialer');
      }
    } catch (e) {
      print('❌ [CallBookingScreen] Error opening dialer: $e');
      _showSnackBar('Error opening dialer');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.contains('Error') ? Colors.red : const Color(0xFF009869),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// Data Model for Phone Numbers
class PhoneNumber {
  final String number;
  final String displayNumber;

  PhoneNumber({
    required this.number,
    required this.displayNumber,
  });
}