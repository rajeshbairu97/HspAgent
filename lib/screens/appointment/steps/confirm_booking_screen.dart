import 'package:flutter/material.dart';
import '../../../api/booking_api.dart';
import '../../../api/followup_api.dart';
import '../../../models/booking_data.dart';
import '../../../models/payment_details.dart';
import '../../../providers/booking_provider.dart';
import '../payment/pay_tobook_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ConfirmBookingScreen extends StatefulWidget {
  const ConfirmBookingScreen({Key? key}) : super(key: key);

  @override
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends State<ConfirmBookingScreen> {
  bool _loading = false;
  bool _isFollowUp = false;
  String _followUpDate = '';
  String _lastVisitDate = '';

  @override
  void initState() {
    super.initState();
    _checkFollowUp();
  }

  Future<void> _checkFollowUp() async {
    if (!BookingData.isValidRegNo) {
      _isFollowUp = false;
      setState(() {});
      return;
    }

    setState(() {
      _loading = true;
    });

    final response = await FollowUpApi().getFollowUpDate(
      regNo: BookingData.patientId,
      doctorId: BookingData.selectedDoctor?.doctorId ?? 0,
      selectedDate: BookingData.selectedDateDBFormat,
      doctorsFollowUpLimit:
      (BookingData.selectedDoctor?.followUpVisitCount ?? 0).toString(),
    );

    if (response.code == 200 && response.followupDate.isNotEmpty) {
      _isFollowUp = true;
      _followUpDate = response.followupDate;
      _lastVisitDate = response.lastVisit;
    }

    setState(() {
      _loading = false;
    });
  }

  // ✅ ADD THIS HELPER METHOD
  String _twoDigits(int n) {
    if (n >= 10) return "$n";
    return "0$n";
  }


  Future<void> _confirmBooking() async {
    setState(() {
      _loading = true;
    });

    final now = DateTime.now();
    final currentDate = "${now.year}${_twoDigits(now.month)}${_twoDigits(now.day)}";
    final currentTime = "${_twoDigits(now.hour)}${_twoDigits(now.minute)}${_twoDigits(now.second)}";
    final currentDateTime = "${currentDate}${currentTime}";

    PaymentDetails.transactionId = "${currentDateTime}${BookingData.mobileNumber}";

    final transactionId = PaymentDetails.transactionId;
        // "${DateTime.now().toIso8601String().replaceAll(RegExp(r'[-:.T]'), '')}${BookingData.mobileNumber}";

    final visitType = _isFollowUp ? "2" : "1";

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId') ?? 0;

    print("UserId of account - $userId");


    final response = await BookingApi().insertPatientBookingDetails(
      userId: userId, // TODO Add UserId
      hospitalId: 0,
      shiftId: BookingData.selectedShift?.shiftId ?? 0,
      doctorId: BookingData.selectedDoctor?.doctorId ?? 0,
      registrationNo: BookingData.registrationNo,
      patientId: BookingData.patientId, //TODO Add Patient Id
      patientName: BookingData.patientName,
      mobileNumber: BookingData.mobileNumber,
      gender: BookingData.gender,
      age: BookingData.age,
      houseName: BookingData.houseName,
      place: BookingData.place,
      tokenNo: BookingData.selectedToken!.tokenNo,
      tokenId: BookingData.selectedToken?.tokenId ?? 0,
      tokenVersion: BookingData.selectedToken?.tokenVersion ?? 0,
      opDate: BookingData.selectedDateDBFormat,
      opTime: BookingData.selectedToken!.opTime.date.substring(11, 19),
      followUpDate: _followUpDate,
      visitType: visitType,
      transactionId: transactionId,
      amount: (BookingData.selectedDoctor?.fee ?? 0).toString(),
    );

    setState(() {
      _loading = false;
    });

    // if (response.code == 200) {
    //   final bookingId = response.bookingId;
    //   BookingData.bookingId=bookingId;
    //   if (visitType == "1") {
    //     Navigator.push(
    //       context,
    //       MaterialPageRoute(builder: (context) => const PayToBookScreen()),
    //     );
    //
    //   } else {
    //     ScaffoldMessenger.of(context).showSnackBar(
    //       const SnackBar(content: Text("Follow-up booking confirmed")),
    //     );
    //   }
    // } else {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(content: Text(response.message ?? "Error booking token")),
    //   );
    // }

    if (response.code == 200) {
      final bookingId = response.bookingId;
      BookingData.bookingId = bookingId;

      if (visitType == "1") {
        // ✅ UPDATED: Use await Navigator.push to get payment result
        final paymentResult = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PayToBookScreen()),
        );

        // ✅ THIS RUNS WHEN PAYMENT SCREEN POPS
        _handlePaymentResult(paymentResult);

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Follow-up booking confirmed")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response.message ?? "Error booking token")),
      );
    }
  }


  void _handlePaymentResult(dynamic paymentResult) {
    print('🔄 Payment screen closed with result: $paymentResult');

    if (paymentResult == true) {
      // Payment was successful
      print('✅ Payment was successful!');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment completed successfully! Token booked.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );

      // You can also navigate to success screen or refresh data
      _navigateToBookingSuccess();

    } else if (paymentResult == false) {
      // Payment failed
      print('❌ Payment failed or was cancelled');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment was not completed. Please try again.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
    } else {
      // Payment screen was closed without result (back button, etc.)
      print('⚠️ Payment screen closed without result');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment process was interrupted.'),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 2),
        ),
      );
    }

    // Optional: Check PaymentDetails directly for more info
    print('📋 Payment Details:');
    print('  isPaymentDone: ${PaymentDetails.isPaymentDone}');
    print('  paymentResultCode: ${PaymentDetails.paymentResultCode}');
    print('  easePayId: ${PaymentDetails.easePayId}');
  }

  void _navigateToBookingSuccess() {
    Provider.of<BookingProvider>(context, listen: false).nextStep();

    // You can navigate to a success screen or just show a message
    // Navigator.pushAndRemoveUntil(
    //   context,
    //   MaterialPageRoute(builder: (context) => const BookingSuccessScreen()),
    //   (route) => false,
    // );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Widget _buildFeeLayout() {
    final doctor = BookingData.selectedDoctor;

    var totalFee =doctor!.fee;



    if(BookingData.isValidRegNo)
      {
        totalFee = doctor.fee;
      }else{
      final tf = ((double.tryParse(doctor.fee ?? '0') ?? 0) +
          (double.tryParse(doctor.patientRegistrationFee ?? '0') ?? 0))
          .round(); // or .toInt() if you prefer truncating


      totalFee = tf.toString();
    }

    BookingData.totalFee=totalFee;

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Fee Details",
              style: TextStyle(fontSize: 20, color: Colors.red),
            ),
            const SizedBox(height: 8),
            _buildDetailRow("Doctor Fee", totalFee.toString()),
            _buildDetailRow(
                "Convenience Fee", doctor.onlineBookingFee.toString() ?? "-"),
            const Divider(),
            _buildDetailRow("Total Fee", totalFee.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildFollowUpLayout() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Follow-Up Visit",
              style: TextStyle(fontSize: 20, color: Colors.red),
            ),
            const SizedBox(height: 8),
            _buildDetailRow("Last Visit", _lastVisitDate),
            _buildDetailRow("Follow-Up Upto", _followUpDate),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctorName = BookingData.selectedDoctor?.doctorName ?? "-";
    final tokenNo = BookingData.selectedToken?.tokenNo.toString() ?? "-";

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Text("Your appointment with",
                style: Theme.of(context).textTheme.titleMedium),
            Text(doctorName,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18)),
            Text("on ${BookingData.selectedDateFormatted} is confirmed"),
            const SizedBox(height: 16),
            _isFollowUp ? _buildFollowUpLayout() : _buildFeeLayout(),
            const SizedBox(height: 16),
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildDetailRow("Patient Name", BookingData.patientName),
                    _buildDetailRow(
                        "Mobile No", BookingData.mobileNumber),
                    _buildDetailRow(
                        "Registration No", BookingData.registrationNo),
                    _buildDetailRow("Token No", tokenNo),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _confirmBooking,
              child:
              Text(_isFollowUp ? "Proceed To Book" : "Proceed To Pay"),
            ),
          ],
        ),
      ),
    );
  }
}
