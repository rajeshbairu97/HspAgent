import 'package:intl/intl.dart';
import 'package:tchapp/models/patient_models.dart';
import '../screens/appointment/steps/select_department_step.dart';
import 'doctor.dart';
import '../models/doctor.dart';
import '../models/shift_details.dart';
import '../models/token_details.dart';

class BookingData {
  // --- Date Selection ---
  static DateTime? selectedDate;
  static String selectedDateFormatted = "";
  static String selectedDateDBFormat = "";
  static String selectedTokenFormat = "";
  static String followUpDateDBFormat = "";
  static int selectedDay = 0;

  // --- Department Selection ---
  static Department? selectedDepartment;

  // --- Doctor Selection ---
  static Doctor? selectedDoctor;

  // --- Shift Details ---
  static List<ShiftDetails> doctorShiftList = [];
  static ShiftDetails? selectedShift;

  // --- Token Selection ---
  static List<TokenDetails> availableTokens = [];
  static List<TokenDetails> bookedTokens = [];
  static TokenDetails? selectedToken;

  // --- Patient Details ---
  static String patientName = "";
  static String mobileNumber = "";
  static String age = "";
  static int gender = 0;
  static String place = "";
  static String houseName = "";
  static String registrationNo = "";
  static String patientId = "0";
  static bool isValidRegNo = false;

  static String totalFee = "";

  static String bookingId = "";

// --- Cached patient list ---
  static List<Patient> patientDetailsList = [];


  // --- Utility methods to update dates ---
  static void setSelectedDate(DateTime date) {
    selectedDate = date;
    selectedDateFormatted = _formatLocalDate(date);
    selectedDateDBFormat = _formatDBDate(date);
    selectedTokenFormat = _formatTokenDate(date);

    // Follow-up date after 7 days
    followUpDateDBFormat = _formatDBDate(date.add(const Duration(days: 7)));

    selectedDay = _getDayValue(date.weekday);
  }

  static String _formatLocalDate(DateTime date) {
    final day = date.day;
    final suffix = _daySuffix(day);
    return "${DateFormat('MMMM').format(date)} $day$suffix";
  }

  static String _formatDBDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String _formatTokenDate(DateTime date) {
    return DateFormat('yyyyMMdd').format(date);
  }

  static int _getDayValue(int weekday) {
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

  static String _daySuffix(int day) {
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

  // --- Reset methods ---
  static void resetDepartment() {
    selectedDepartment = null;
  }

  static void resetDoctor() {
    selectedDoctor = null;
    doctorShiftList.clear();
    selectedShift = null;
  }

  static void resetShift() {
    doctorShiftList.clear();
    selectedShift = null;
  }

  static void resetTokens() {
    availableTokens.clear();
    bookedTokens.clear();
    selectedToken = null;
  }
}
