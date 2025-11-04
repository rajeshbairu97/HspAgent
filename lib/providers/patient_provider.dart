import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/get_patients_api.dart';
import '../models/patient_models.dart';

class PatientDetailsProvider with ChangeNotifier {
  String name = "";
  String mobileNo = "";
  String age = "";
  String street = "";
  String houseName = "";
  String regNo = "";
  String patientId = "";

  int selectedGender = 0; // 1: Male, 2: Female, 3: Other
  int patientType = 1; // 0: ExPatient, 1: NewPatient

  List<Patient> allPatients = [];

  void setGender(int gender) {
    selectedGender = gender;
    notifyListeners();
  }

  void setPatientType(int type) {
    patientType = type;
    notifyListeners();
  }

  void setField(String key, String value) {
    switch (key) {
      case 'name':
        name = value;
        break;
      case 'mobile':
        mobileNo = value;
        break;
      case 'age':
        age = value;
        break;
      case 'street':
        street = value;
        break;
      case 'house':
        houseName = value;
        break;
      case 'regNo':
        regNo = value;
        break;
    }
    notifyListeners();
  }

  String? validateFields() {
    if (patientType == 0 && regNo.isEmpty) return "Enter valid RegNo";
    if (name.isEmpty) return "Name is missing";
    if (mobileNo.length != 10) return "Enter valid mobile number";
    if (age.isEmpty) return "Age is missing";
    if (houseName.isEmpty) return "House Name missing";
    if (street.isEmpty) return "Street missing";
    if (selectedGender == 0) return "Select Gender";
    return null;
  }

  BookToken getBookToken() {
    return BookToken(
      patientName: name.toUpperCase(),
      mobileNumber: mobileNo,
      age: age,
      place: street.toUpperCase(),
      houseName: houseName.toUpperCase(),
      gender: selectedGender,
      registrationNo: regNo.isEmpty ? "0" : regNo,
    );
  }

  // Fetch patient list once
  Future<void> fetchPatients(String mobile) async {
    final api = GetPatientsApi();
    final response = await api.getPatientDetailsList(mobile);
    allPatients = response.patientDetailsList;
    notifyListeners();
  }

  // Search patient from stored list by RegNo
  bool searchPatientByRegNo(String regNumber) {
    print('🔍 Searching for Patient $regNumber');

    final patient = allPatients.firstWhere(
          (p) => p.regNo.trim().toUpperCase() == regNumber.trim().toUpperCase(),
      orElse: () => Patient(),
    );

    if (patient.regNo.isNotEmpty) {
      name = patient.patientName;
      mobileNo = patient.phone;

      // 🧮 Calculate age from DOB (if valid)
      if (patient.dob.date.isNotEmpty) {
        try {
          final dob = DateTime.parse(patient.dob.date);
          final now = DateTime.now();
          int calculatedAge = now.year - dob.year;
          if (now.month < dob.month ||
              (now.month == dob.month && now.day < dob.day)) {
            calculatedAge--;
          }
          age = calculatedAge.toString();
        } catch (e) {
          print("⚠️ DOB parsing failed: $e");
          age = ""; // fallback
        }
      } else {
        age = "";
      }

      street = patient.street;
      houseName = patient.address;
      selectedGender = patient.gender;

      patientId = patient.patientId;

      notifyListeners();
      return true;
    }

    return false;
  }





  Future<void> saveLastEnteredDetails() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('lastName', name);
    prefs.setString('lastMobile', mobileNo);
    prefs.setString('lastAge', age);
    prefs.setString('lastStreet', street);
    prefs.setString('lastHouse', houseName);
    prefs.setInt('lastGender', selectedGender);
    prefs.setString('lastRegNo', regNo);
  }

  Future<void> loadLastEnteredDetails() async {
    final prefs = await SharedPreferences.getInstance();
    name = prefs.getString('lastName') ?? "";
    mobileNo = prefs.getString('lastMobile') ?? "";
    age = prefs.getString('lastAge') ?? "";
    street = prefs.getString('lastStreet') ?? "";
    houseName = prefs.getString('lastHouse') ?? "";
    selectedGender = prefs.getInt('lastGender') ?? 0;
    regNo = prefs.getString('lastRegNo') ?? "";
    notifyListeners();
  }
}
