import 'package:flutter/material.dart';

class BookingModel {
  DateTime? selectedDate;
  String? departmentId;
  String? departmentName;
  String? doctorId;
  String? doctorName;
  String? shiftId;
  String? tokenId;
  Map<String, dynamic>? patientDetails;
  Map<String, dynamic>? paymentInfo;
}

class BookingProvider extends ChangeNotifier {
  final BookingModel booking = BookingModel();

  int _step = 0;
  int get step => _step;

  void nextStep() {
    if (_step < 7) {
      _step++;
      notifyListeners();
    }
  }

  void prevStep() {
    if (_step > 0) {
      _step--;
      notifyListeners();
    }
  }

  void goToStep(int idx) {
    _step = idx.clamp(0, 7);
    notifyListeners();
  }

  // setters
  void setDate(DateTime date) {
    booking.selectedDate = date;
    notifyListeners();
  }

  void setDepartment(String id, String name) {
    booking.departmentId = id;
    booking.departmentName = name;
    notifyListeners();
  }

  void setDoctor(String id, String name) {
    booking.doctorId = id;
    booking.doctorName = name;
    notifyListeners();
  }

  void setShift(String id) {
    booking.shiftId = id;
    notifyListeners();
  }

  void setToken(String id) {
    booking.tokenId = id;
    notifyListeners();
  }

  void setPatientDetails(Map<String, dynamic> details) {
    booking.patientDetails = details;
    notifyListeners();
  }

  void setPaymentInfo(Map<String, dynamic> info) {
    booking.paymentInfo = info;
    notifyListeners();
  }

  void resetBooking() {
    booking.selectedDate = null;
    booking.departmentId = null;
    booking.doctorId = null;
    booking.shiftId = null;
    booking.tokenId = null;
    booking.patientDetails = null;
    booking.paymentInfo = null;
    _step = 0;
    notifyListeners();
  }
}
