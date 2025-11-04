import 'package:flutter/material.dart';
import 'package:tchapp/screens/appointment/steps/booking_done_screen.dart';
import 'package:tchapp/screens/appointment/steps/confirm_booking_screen.dart';
import 'package:tchapp/screens/appointment/steps/select_date_step.dart';
import 'package:tchapp/screens/appointment/steps/select_department_step.dart';
import 'package:tchapp/screens/appointment/steps/select_doctor_step.dart';
import 'package:tchapp/screens/appointment/steps/select_patient_details_screen.dart';
import 'package:tchapp/screens/appointment/steps/select_shift_screen.dart';
import 'package:tchapp/screens/appointment/steps/select_token_screen.dart';
import '../../providers/booking_provider.dart';
import 'package:provider/provider.dart';

// import other steps as they are created

class BaseAppointmentScreen extends StatelessWidget {
  const BaseAppointmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: BookingProvider(),
      child: const _BaseAppointmentInner(),
    );
  }
}

class _BaseAppointmentInner extends StatelessWidget {
  const _BaseAppointmentInner({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context);
    final step = bookingProvider.step;

    return WillPopScope(
      onWillPop: () async {
        if (step == 0) {
          Navigator.popUntil(context, (route) => route.isFirst);
        } else if (step == 7) {
          // ✅ AT BOOKING DONE SCREEN - CLOSE COMPLETELY AND GO TO HOME
          Navigator.popUntil(context, (route) => route.isFirst);
        }  else {
          bookingProvider.prevStep();
        }
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_getStepTitle(step)),
          centerTitle: true,
          backgroundColor: Colors.teal,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              // progress indicator / stepper
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: List.generate(8, (i) {
                    final active = i == step;
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? Colors.green
                              : Colors.green.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              // Step content - Lazy load only current step
              Expanded(
                child: _buildStep(step),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(int step) {
    switch (step) {
      case 0:
        return const SelectDateStep();
      case 1:
        return const SelectDepartmentStep();
      case 2:
        return const SelectDoctorStep();
      case 3:
        return const SelectShiftScreen();
      case 4:
        return const SelectTokenScreen();
      case 5:
        return const PatientDetailsScreen();
      case 6:
        return const ConfirmBookingScreen();
      case 7:
        return const BookingDoneScreen();
      default:
        return const Center(child: Text('Book Appointment'));
    }
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 0:
        return 'Select Date';
      case 1:
        return 'Select Department';
      case 2:
        return 'Select Doctor';
      case 3:
        return 'Select Shift';
      case 4:
        return 'Select Token';
      case 5:
        return 'Patient Details';
      case 6:
        return 'Confirm Payment';
      case 7:
        return 'Booking Done';
      default:
        return 'Book Appointment';
    }
  }
}

