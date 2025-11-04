// models/booking_history_model.dart
class ShiftTime {
  final String date;

  ShiftTime({this.date = ''});

  factory ShiftTime.fromJson(Map<String, dynamic> json) {
    return ShiftTime(
      date: json['date']?.toString() ?? '',
    );
  }
}

class BookingHistory {
  final int bookingId;
  final String doctorName;
  final String patientName;
  final String mobileNumber;
  final String address;
  final String place;
  final String age;
  final int gender;
  final String regNo;
  final int tokenNo;
  final ShiftTime opDate;
  final ShiftTime opTime;
  final int isCancelled;
  final String paymentId;
  final String transactionId;
  final String amount;
  final String easePayId;
  final String easebuzzId;
  final String refundId;
  final String merchantRefundId;
  final String topdOprId;
  final int todOpbStatus;
  final ShiftTime createdDate;
  final String paymentStatus;
  final String remarks;

  BookingHistory({
    required this.bookingId,
    required this.doctorName,
    required this.patientName,
    required this.mobileNumber,
    required this.address,
    required this.place,
    required this.age,
    required this.gender,
    required this.regNo,
    required this.tokenNo,
    required this.opDate,
    required this.opTime,
    required this.isCancelled,
    required this.paymentId,
    required this.transactionId,
    required this.amount,
    required this.easePayId,
    required this.easebuzzId,
    required this.refundId,
    required this.merchantRefundId,
    required this.topdOprId,
    required this.todOpbStatus,
    required this.createdDate,
    required this.paymentStatus,
    required this.remarks,
  });

  factory BookingHistory.fromJson(Map<String, dynamic> json) {
    return BookingHistory(
      bookingId: _parseInt(json['BookingId']) ?? -1,
      doctorName: _parseString(json['DoctorName']),
      patientName: _parseString(json['PatientName']),
      mobileNumber: _parseString(json['MobileNumber']),
      address: _parseString(json['Address']),
      place: _parseString(json['Place']),
      age: _parseString(json['Age']),
      gender: _parseInt(json['Gender']) ?? 0,
      regNo: _parseString(json['RegNo']),
      tokenNo: _parseInt(json['TokenNo']) ?? -1,
      opDate: _parseShiftTime(json['OPDate']),
      opTime: _parseShiftTime(json['OPTime']),
      isCancelled: _parseInt(json['BookingStatus'] ?? json['isCancelled']) ?? -1,
      paymentId: _parseString(json['PaymentId']),
      transactionId: _parseString(json['TransactionId']),
      amount: _parseString(json['Amount']),
      easePayId: _parseString(json['EasePayId']),
      easebuzzId: _parseString(json['EasebuzzId']),
      refundId: _parseString(json['RefundId']),
      merchantRefundId: _parseString(json['MerchantRefundId']),
      topdOprId: _parseString(json['TOPD_OPR_ID']),
      todOpbStatus: _parseInt(json['TOD_OPB_Status']) ?? -1,
      createdDate: _parseShiftTime(json['CreatedDate']),
      paymentStatus: _parseString(json['PaymentStatus']),
      remarks: _parseString(json['Remarks']),
    );
  }

  // Safe integer parsing
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value);
    }
    if (value is double) {
      return value.toInt();
    }
    return null;
  }

  // Safe string parsing
  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  // Safe ShiftTime parsing
  static ShiftTime _parseShiftTime(dynamic value) {
    try {
      if (value is Map<String, dynamic>) {
        return ShiftTime.fromJson(value);
      } else if (value is String) {
        return ShiftTime.fromJson({'date': value});
      } else {
        return ShiftTime.fromJson({'date': ''});
      }
    } catch (e) {
      print('❌ Error parsing ShiftTime: $e');
      return ShiftTime.fromJson({'date': ''});
    }
  }

  // Helper method to convert to map for debugging
  Map<String, dynamic> toDebugMap() {
    return {
      'bookingId': bookingId,
      'doctorName': doctorName,
      'patientName': patientName,
      'mobileNumber': mobileNumber,
      'address': address,
      'place': place,
      'age': age,
      'gender': gender,
      'regNo': regNo,
      'tokenNo': tokenNo,
      'isCancelled': isCancelled,
      'paymentId': paymentId,
      'transactionId': transactionId,
      'amount': amount,
      'easePayId': easePayId,
      'easebuzzId': easebuzzId,
      'refundId': refundId,
      'merchantRefundId': merchantRefundId,
      'topdOprId': topdOprId,
      'todOpbStatus': todOpbStatus,
      'paymentStatus': paymentStatus,
      'remarks': remarks,
    };
  }
}

class BookingHistoryResponse {
  final int code;
  final List<BookingHistory> bookingsList;

  BookingHistoryResponse({
    required this.code,
    required this.bookingsList,
  });

  factory BookingHistoryResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = json['BookingsList'] ?? [];
    return BookingHistoryResponse(
      code: json['code'] ?? 195,
      bookingsList: list.map((item) => BookingHistory.fromJson(item)).toList(),
    );
  }
}