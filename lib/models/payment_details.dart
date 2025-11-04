// payment_models.dart
class PaymentDetails {
  static String transactionId = "";
  static String totalFee = "";
  static String paymentDes = "Doctor Consultation";
  static String userName = "";
  static String userMobile = "";
  static String userEmail = "bluefoxmobileapps@gmail.com";
  static String easePayId = "";
  static String merchantRefundId = "";
  static bool isPaymentDone = false;
  static int paymentResultCode = 0;
  static bool isRecheckStarted = false;
}

class PaymentKeyResponse {
  final int status;
  final String data;

  PaymentKeyResponse({required this.status, required this.data});

  factory PaymentKeyResponse.fromJson(Map<String, dynamic> json) {
    return PaymentKeyResponse(
      status: json['status'] ?? 0,
      data: json['data'] ?? '',
    );
  }
}

class RecheckPaymentResponse {
  final bool status;
  final dynamic msg;

  RecheckPaymentResponse({required this.status, required this.msg});

  factory RecheckPaymentResponse.fromJson(Map<String, dynamic> json) {
    return RecheckPaymentResponse(
      status: json['status'] ?? false,
      msg: json['msg'],
    );
  }
}

class BookToken {
  int tokenId = 0;
  int tokenVersion = 0;
  String transactionId = "0";
  String amount = "0";
  String easePayId = "0";
  String merchantRefundId = "0";
}