import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/booking_data.dart';
import 'package:provider/provider.dart';
import '../../../providers/booking_provider.dart';

class SelectDateStep extends StatefulWidget {
  const SelectDateStep({super.key});

  @override
  State<SelectDateStep> createState() => _SelectDateStepState();
}

class _SelectDateStepState extends State<SelectDateStep> {
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _setInitialDate(selectedDate);
  }

  void _setInitialDate(DateTime date) {
    BookingData.selectedDate = date;
    BookingData.selectedDateFormatted = _formatLocalDate(date);
    BookingData.selectedDateDBFormat = _formatDBDate(date);
    BookingData.selectedTokenFormat = _formatTokenDate(date);

    // Follow-up date after 7 days
    BookingData.followUpDateDBFormat =
        _formatDBDate(date.add(const Duration(days: 7)));

    BookingData.selectedDay = _getDayValue(date.weekday);
  }

  String _formatLocalDate(DateTime date) {
    final day = date.day;
    final suffix = _daySuffix(day);
    return "${DateFormat('MMMM').format(date)} $day$suffix";
  }

  String _formatDBDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String _formatTokenDate(DateTime date) {
    return DateFormat('yyyyMMdd').format(date);
  }

  int _getDayValue(int weekday) {
    switch (weekday) {
      case DateTime.sunday:
        return 1;
      case DateTime.monday:
        return 2;
      case DateTime.tuesday:
        return 4;
      case DateTime.wednesday:
        return 8;
      case DateTime.thursday:
        return 16;
      case DateTime.friday:
        return 32;
      case DateTime.saturday:
        return 64;
      default:
        return 0;
    }
  }

  String _daySuffix(int day) {
    if (day >= 11 && day <= 13) return "th";
    switch (day % 10) {
      case 1:
        return "st";
      case 2:
        return "nd";
      case 3:
        return "rd";
      default:
        return "th";
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            CalendarDatePicker(
              initialDate: selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onDateChanged: (date) {
                if (date.weekday == DateTime.sunday) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Booking not allowed on Sundays")),
                  );
                  return;
                }
                setState(() {
                  selectedDate = date;
                  _setInitialDate(date); // update global BookingData
                });
              },
            ),
            const SizedBox(height: 16),
            Text(
              "Selected Date: ${_formatLocalDate(selectedDate)}",
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // Move to next step using BookingProvider
                    bookingProvider.nextStep();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "Book Appointment",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
