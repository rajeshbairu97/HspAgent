class ShiftTime {
  String date;

  ShiftTime({this.date = ""});

  factory ShiftTime.fromJson(Map<String, dynamic> json) {
    return ShiftTime(
      date: json['date']?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date,
  };
}

class Patient {
  String patientId;
  String regNo;
  String patientName;
  int gender;
  String phone;
  String address;
  String street;
  ShiftTime dob;

  Patient({
    this.patientId = "0",
    this.regNo = "",
    this.patientName = "",
    this.gender = 0,
    this.phone = "",
    this.address = "",
    this.street = "",
    ShiftTime? dob,
  }) : dob = dob ?? ShiftTime();

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      patientId: json['PatientId']?.toString() ?? "0",
      regNo: json['RegNo']?.toString() ?? "",
      patientName: json['PatientName']?.toString() ?? "",
      gender: int.tryParse(json['Gender']?.toString() ?? "") ?? 0,
      phone: json['Phone']?.toString() ?? "",
      address: json['Address']?.toString() ?? "",
      street: json['Street']?.toString() ?? "",
      dob: ShiftTime.fromJson(json['DOB'] ?? {}),
    );
  }


  Map<String, dynamic> toJson() => {
    'PatientId': patientId,
    'RegNo': regNo,
    'PatientName': patientName,
    'Gender': gender,
    'Phone': phone,
    'Address': address,
    'Street': street,
    'DOB': dob.toJson(),
  };
}

class GetPatientsDetailsListResponse {
  int code;
  List<Patient> patientDetailsList;

  GetPatientsDetailsListResponse({
    this.code = 195,
    List<Patient>? patientDetailsList,
  }) : patientDetailsList = patientDetailsList ?? [];

  factory GetPatientsDetailsListResponse.fromJson(Map<String, dynamic> json) {
    var list = json['PatientDetaislList'] as List? ?? [];
    return GetPatientsDetailsListResponse(
      code: json['code'] is int
          ? json['code']
          : int.tryParse(json['code']?.toString() ?? "") ?? 195,
      patientDetailsList: list.map((e) => Patient.fromJson(e)).toList(),
    );
  }
}

class BookToken {
  String patientName;
  String mobileNumber;
  String age;
  String place;
  String houseName;
  int gender;
  String registrationNo;
  String patientId;

  BookToken({
    this.patientName = "",
    this.mobileNumber = "",
    this.age = "",
    this.place = "",
    this.houseName = "",
    this.gender = 0,
    this.registrationNo = "0",
    this.patientId="",
  });
}
