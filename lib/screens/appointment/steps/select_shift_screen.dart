import 'package:flutter/material.dart';
import '../../../api/doctor_shift_api.dart';
import '../../../models/booking_data.dart';
import '../../../models/shift_details.dart';
import '../../../providers/booking_provider.dart';
import '../../../widgets/shift_card.dart';
import '../../../providers/booking_provider.dart';
import 'package:provider/provider.dart';

class SelectShiftScreen extends StatefulWidget {
  const SelectShiftScreen({Key? key}) : super(key: key);

  @override
  State<SelectShiftScreen> createState() => _SelectShiftScreenState();
}

class _SelectShiftScreenState extends State<SelectShiftScreen> {
  bool _isLoading = true;
  bool _isEmpty = false;
  List<ShiftDetails> _shiftList = [];

  @override
  void initState() {
    super.initState();
    _fetchShifts();
  }

  Future<void> _fetchShifts() async {
    print("🟦 Fetching shift details for selected doctor...");
    final doctorId = BookingData.selectedDoctor?.doctorId ?? -1;

    try {
      final list = await DoctorShiftApi().getDoctorShiftDetails(doctorId);
      setState(() {
        _shiftList = list;
        _isEmpty = list.isEmpty;
        _isLoading = false;
      });
      print("✅ Shift details fetched: ${list.length}");
    } catch (e) {
      print("❌ Error loading shift details: $e");
      setState(() {
        _isEmpty = true;
        _isLoading = false;
      });
    }
  }

  bool _checkShiftAvailability(ShiftDetails shift) {
    final selectedDay = BookingData.selectedDay;
    final days = _findDays(shift.daysAvailable);
    return days.contains(selectedDay);
  }

  /// Convert bitmask to list of days like Kotlin version
  List<int> _findDays(int sum) {
    final dayValues = [1, 2, 4, 8, 16, 32, 64];
    final days = <int>[];
    var remaining = sum;

    for (var i = dayValues.length - 1; i >= 0; i--) {
      if (remaining >= dayValues[i]) {
        remaining -= dayValues[i];
        switch (i) {
          case 0:
            days.add(1); // Sunday
            break;
          case 1:
            days.add(2); // Monday
            break;
          case 2:
            days.add(4); // Tuesday
            break;
          case 3:
            days.add(8); // Wednesday
            break;
          case 4:
            days.add(16); // Thursday
            break;
          case 5:
            days.add(32); // Friday
            break;
          case 6:
            days.add(64); // Saturday
            break;
        }
      }
    }
    return days;
  }

  void _onShiftSelected(ShiftDetails shift) {
    BookingData.selectedShift = shift;
    print("✅ Shift selected: ${shift.shiftName}");

    Provider.of<BookingProvider>(context, listen: false).nextStep();

    // Navigator.pushNamed(context, '/nextStep');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.calendar_today, size: 100, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "Sorry! No Shift Available",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _shiftList.length,
      itemBuilder: (context, index) {
        final shift = _shiftList[index];
        final available = _checkShiftAvailability(shift);
        return ShiftCard(
          shift: shift,
          isAvailable: available,
          onSelect: () => _onShiftSelected(shift),
        );
      },
    );
  }

}
