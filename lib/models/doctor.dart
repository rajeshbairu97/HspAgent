class Doctor {
  final int doctorId;
  final String doctorName;
  final String department;
  final String qualification;
  final String regNo;
  final int followUpVisitCount;
  final int isLeave;
  final String fee;
  final String patientRegistrationFee;
  final String onlineBookingFee;
  final String totalFee;
  final int advanceBookingDays;

  Doctor({
    required this.doctorId,
    required this.doctorName,
    required this.department,
    required this.qualification,
    required this.regNo,
    required this.followUpVisitCount,
    required this.isLeave,
    required this.fee,
    required this.patientRegistrationFee,
    required this.onlineBookingFee,
    required this.totalFee,
    required this.advanceBookingDays,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    int safeParseInt(dynamic value) {
      if (value == null) return 0;
      final str = value.toString().trim();
      if (str.isEmpty) return 0;
      return int.tryParse(str) ?? 0;
    }

    return Doctor(
      doctorId: safeParseInt(json['DoctorId']),
      doctorName: json['DoctorName']?.toString() ?? '',
      department: json['Department']?.toString() ?? '',
      qualification: json['Qualification']?.toString() ?? '',
      regNo: json['RegNo']?.toString() ?? '',
      followUpVisitCount: safeParseInt(json['FollowUpVisitCount']),
      isLeave: safeParseInt(json['IsLeave']),
      fee: json['Fee']?.toString() ?? '',
      patientRegistrationFee: json['PatientRegistrationFee']?.toString() ?? '',
      onlineBookingFee: json['OnlineBookingFee']?.toString() ?? '',
      totalFee: json['TotalFee']?.toString() ?? '',
      advanceBookingDays: safeParseInt(json['AdvanceBookingDays']),
    );
  }
}
