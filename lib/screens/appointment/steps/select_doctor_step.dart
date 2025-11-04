import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../api/doctor_api.dart';
import '../../../models/booking_data.dart';
import '../../../models/doctor.dart';
import '../../../providers/booking_provider.dart';
import '../../../utils/util_functions.dart';

class SelectDoctorStep extends StatefulWidget {
  const SelectDoctorStep({super.key});

  @override
  State<SelectDoctorStep> createState() => _SelectDoctorStepState();
}

class _SelectDoctorStepState extends State<SelectDoctorStep> {
  final DoctorApi _doctorApi = DoctorApi();
  List<Doctor> _doctors = [];
  bool _isLoading = false;
  bool _isEmpty = false;

  @override
  void initState() {
    super.initState();
    print('🩺 [SelectDoctorStep] initState called');
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    print('🩺 [SelectDoctorStep] _fetchDoctors() triggered');
    print('📅 Selected Date: ${BookingData.selectedDateDBFormat}');
    print('🏥 Selected Department: ${BookingData.selectedDepartment
        ?.DepartmentName}');

    if (BookingData.selectedDepartment == null ||
        BookingData.selectedDateDBFormat.isEmpty) {
      print('⚠️ Missing required selection (Date or Department).');
      setState(() => _isEmpty = true);
      return;
    }

    setState(() {
      _isLoading = true;
      _isEmpty = false;
    });

    try {
      print('🌐 Calling Doctor API...');
      final allDoctors =
      await _doctorApi.getDoctorsByDate(BookingData.selectedDateDBFormat);

      print('✅ Doctor API returned ${allDoctors.length} doctors.');
      print('🔎 Filtering doctors by department ID: ${BookingData
          .selectedDepartment!.DepartmentId}');

      // Filter by selected department
      final filteredDoctors = allDoctors
          .where((doc) =>
      int.parse(doc.department) == BookingData.selectedDepartment!.DepartmentId)
          .toList();


      print('✅ ${filteredDoctors.length} doctors after department filter.');

      setState(() {
        _doctors = filteredDoctors;
        _isEmpty = filteredDoctors.isEmpty;
      });

      if (_isEmpty) {
        print('⚠️ No doctors found for the selected department.');
      }
    } catch (e, stack) {
      print('❌ Error fetching doctors: $e');
      print(stack);
      UtilFunctions.showToast(context, "Failed to fetch doctors");
      setState(() {
        _isEmpty = true;
      });
    } finally {
      print('🩺 [SelectDoctorStep] Fetch complete. Updating UI...');
      setState(() => _isLoading = false);
    }
  }

  void _selectDoctor(Doctor doctor) {
    print('👆 Doctor selected: ${doctor.doctorName} (ID: ${doctor.doctorId})');
    final selectedDate = BookingData.selectedDateDBFormat;
    final advanceDays = doctor.advanceBookingDays;

    if (_isBookingWithinAdvanceDays(selectedDate, advanceDays)) {
      print('✅ Doctor selection valid within advance booking limit.');
      setState(() {
        BookingData.selectedDoctor = doctor;
      });

      // Move to next step
      Provider.of<BookingProvider>(context, listen: false).nextStep();
    } else {
      print('⛔ Booking beyond advance booking limit ($advanceDays days).');
      UtilFunctions.showToast(
          context, "Advance Booking allowed only up to $advanceDays days");
    }
  }

  bool _isBookingWithinAdvanceDays(String selectedDateStr, int advanceDays) {
    if (advanceDays == 0) return true;

    final selectedDate = DateTime.tryParse(selectedDateStr);
    if (selectedDate == null) return false;

    final today = DateTime.now();
    final lastPossibleBooking = today.add(Duration(days: advanceDays));

    final isValid = !selectedDate.isBefore(today) &&
        !selectedDate.isAfter(lastPossibleBooking);

    print(
        '📆 Checking advance booking window: Selected=$selectedDate | Today=$today | Max=$lastPossibleBooking | Valid=$isValid');
    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    print(
        '🩺 [SelectDoctorStep] build() called | loading=$_isLoading | empty=$_isEmpty');

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _isEmpty
        ? const Center(child: Text("No doctors available"))
        : ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _doctors.length,
      itemBuilder: (context, index) {
        final doctor = _doctors[index];

        return Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: Colors.grey.shade300,
              width: 1.2,
            ),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Availability Indicator
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: doctor.isLeave == 1 ? Colors.red : Colors.green,
                  ),
                ),

                // Doctor Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.doctorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor.qualification,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                // Select Button or On Leave Text
                if (doctor.isLeave == 0)
                  ElevatedButton(
                    onPressed: () => _selectDoctor(doctor),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      "Select",
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                else
                  const Text(
                    "On Leave",
                    style: TextStyle(color: Colors.red, fontSize: 13),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
