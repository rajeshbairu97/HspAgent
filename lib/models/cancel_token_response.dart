// models/cancel_token_response.dart
class RefundData {
  final int bookingId;
  final String patientName;
  final String mobileNumber;
  final String regNo;
  final int paymentId;
  final String transactionId;
  final String amount;
  final String easebuzzId;
  final String merchantRefundId;
  final String refundId;

  RefundData({
    required this.bookingId,
    required this.patientName,
    required this.mobileNumber,
    required this.regNo,
    required this.paymentId,
    required this.transactionId,
    required this.amount,
    required this.easebuzzId,
    required this.merchantRefundId,
    required this.refundId,
  });

  factory RefundData.fromJson(Map<String, dynamic> json) {
    return RefundData(
      bookingId: _parseInt(json['BookingId']) ?? -1,
      patientName: _parseString(json['PatientName']),
      mobileNumber: _parseString(json['MobileNumber']),
      regNo: _parseString(json['RegNo']),
      paymentId: _parseInt(json['PaymentId']) ?? -1,
      transactionId: _parseString(json['TransactionId']),
      amount: _parseString(json['Amount']),
      easebuzzId: _parseString(json['EasebuzzId']),
      merchantRefundId: _parseString(json['MerchantRefundId']),
      refundId: _parseString(json['refund_Id']),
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
}

class CancelTokenResponse {
  final int code;
  final String message;
  final List<RefundData> transactionDetails;

  CancelTokenResponse({
    required this.code,
    required this.message,
    required this.transactionDetails,
  });

  factory CancelTokenResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = json['TransactionDetails'] ?? [];

    return CancelTokenResponse(
      code: _parseInt(json['code']) ?? 195, // Use safe parsing
      message: _parseString(json['message']),
      transactionDetails: list.map((item) {
        try {
          return RefundData.fromJson(item);
        } catch (e) {
          print('❌ Error parsing RefundData item: $e');
          print('❌ Problematic item: $item');
          // Return a default RefundData to avoid breaking the entire list
          return RefundData(
            bookingId: -1,
            patientName: '',
            mobileNumber: '',
            regNo: '',
            paymentId: -1,
            transactionId: '',
            amount: '',
            easebuzzId: '',
            merchantRefundId: '',
            refundId: '',
          );
        }
      }).toList(),
    );
  }

  // Safe integer parsing for CancelTokenResponse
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

  // Safe string parsing for CancelTokenResponse
  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}

