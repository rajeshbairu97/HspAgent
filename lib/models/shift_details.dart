class ShiftDetails {
  int shiftId;
  String shiftName;
  ShiftTime startTime;
  ShiftTime endTime;
  int daysAvailable;

  ShiftDetails({
    required this.shiftId,
    required this.shiftName,
    required this.startTime,
    required this.endTime,
    required this.daysAvailable,
  });

  factory ShiftDetails.fromJson(Map<String, dynamic> json) {
    return ShiftDetails(
      shiftId: json['ShiftId'] is int
          ? json['ShiftId']
          : int.tryParse(json['ShiftId'].toString()) ?? -1,
      shiftName: json['ShiftName'] ?? '',
      startTime: ShiftTime.fromJson(json['StartTime'] ?? {}),
      endTime: ShiftTime.fromJson(json['EndTime'] ?? {}),
      daysAvailable: json['DaysAvailable'] is int
          ? json['DaysAvailable']
          : int.tryParse(json['DaysAvailable'].toString()) ?? 0,
    );
  }
}

class ShiftTime {
  String date;

  ShiftTime({this.date = ''});

  factory ShiftTime.fromJson(Map<String, dynamic> json) {
    return ShiftTime(
      date: json['date'] ?? '',
    );
  }
}
