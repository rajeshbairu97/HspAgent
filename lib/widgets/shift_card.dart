import 'package:flutter/material.dart';
import '../models/shift_details.dart';
import 'package:intl/intl.dart';

class ShiftCard extends StatelessWidget {
  final ShiftDetails shift;
  final VoidCallback onSelect;
  final bool isAvailable;

  const ShiftCard({
    Key? key,
    required this.shift,
    required this.onSelect,
    required this.isAvailable,
  }) : super(key: key);

  String _convertTo12(String timeString) {
    try {
      final inputFormat = DateFormat("HH:mm");
      final date = inputFormat.parse(timeString);
      return DateFormat("hh:mm a").format(date);
    } catch (_) {
      return timeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access the 'date' property of ShiftTime and safely get substring
    final startTimeStr = shift.startTime.date;
    final endTimeStr = shift.endTime.date;

    final startTime = (startTimeStr.length >= 16)
        ? _convertTo12(startTimeStr.substring(11, 16))
        : '';
    final endTime = (endTimeStr.length >= 16)
        ? _convertTo12(endTimeStr.substring(11, 16))
        : '';

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isAvailable)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                width: double.infinity,
                color: Colors.black12,
                alignment: Alignment.center,
                child: const Text(
                  "Not available for selected day",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Text(
                  "Shift Name : ",
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  shift.shiftName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Text(
                  "Shift Timings : ",
                  style: TextStyle(color: Colors.grey),
                ),
                Text(
                  "$startTime - $endTime",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (isAvailable)
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: onSelect,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text("Select"),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
