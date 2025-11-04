import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';
import 'package:easebuzz_flutter/easebuzz_flutter.dart';
import 'package:lottie/lottie.dart'; // Add this package for animations

import '../../../api/booking_api.dart';
import '../../../models/block_token_response.dart';
import '../../../models/booking_data.dart';
import '../../../models/payment_details.dart';

class PayToBookScreen extends StatefulWidget {
  const PayToBookScreen({super.key});

  @override
  State<PayToBookScreen> createState() => _PayToBookScreenState();
}

// ✅ ADD THIS ENUM
enum PaymentStatus {
  processing,
  success,
  failed
}

class _PayToBookScreenState extends State<PayToBookScreen> {
  bool _loading = false;
  final EasebuzzFlutter _easebuzz = EasebuzzFlutter();
  String _paymentResponse = '';
  final BookingApi _api = BookingApi();



  // ✅ ADD THESE STATE VARIABLES
  PaymentStatus _paymentStatus = PaymentStatus.processing;
  String _statusMessage = 'Initializing payment...';



  @override
  void initState() {
  super.initState();
  _initializePayment();
  }

  void _initializePayment() {
  PaymentDetails.totalFee = BookingData.totalFee;
  PaymentDetails.userName = BookingData.patientName;
  PaymentDetails.userMobile = BookingData.mobileNumber;

  WidgetsBinding.instance.addPostFrameCallback((_) {
  _makeAPICall();
  });
  }

  void _makeAPICall() async {
  setState(() {
  _loading = true;
  _paymentStatus = PaymentStatus.processing;
  _statusMessage = 'Initializing payment...';
  });

  try {
  const apiKey = "F17PCLTLK2";
  final txnId = PaymentDetails.transactionId;
  final amount = "1"; // Test amount
  const productInfo = "Doctor Consultation";
  final firstName = PaymentDetails.userName.trim();
  final phone = PaymentDetails.userMobile;
  const email = "bluefoxmobileapps@gmail.com";
  const sUrl = "https://yourwebsite.com/success";
  const fUrl = "https://yourwebsite.com/failure";
  const salt = "K04ENY7ZWJ";

  // Generate hash
  final dataString = "$apiKey|" +
  "$txnId|" +
  "$amount|" +
  "$productInfo|" +
  "$firstName|" +
  "$email|" + "|" + "|" + "|" + "|" + "|" + "|" + "|" + "|" + "|" + "|" + "$salt";

  print('🔑 Hash Data String: $dataString');

  final hash = _generateSHA512Hash(dataString);
  print('🔑 Generated Hash: $hash');

  // Make API call to get access token
  final requestBody = "key=$apiKey" +
  "&txnid=$txnId" +
  "&amount=$amount" +
  "&productinfo=$productInfo" +
  "&firstname=$firstName" +
  "&phone=$phone" +
  "&email=$email" +
  "&surl=$sUrl" +
  "&furl=$fUrl" +
  "&hash=$hash";

  print('📦 Request Body: $requestBody');

  final response = await http.post(
  Uri.parse('https://pay.easebuzz.in/payment/initiateLink'),
  headers: {
  'Content-Type': 'application/x-www-form-urlencoded',
  'Accept': 'application/json',
  },
  body: requestBody,
  );

  print('✅ Response Status: ${response.statusCode}');
  print('✅ Response Body: ${response.body}');

  if (response.statusCode == 200) {
  final responseData = json.decode(response.body);
  final paymentResponse = PaymentKeyResponse.fromJson(responseData);

  if (paymentResponse.status == 1) {
  final accessKey = paymentResponse.data;
  print('🎯 Access Key Received: $accessKey');
  await _initiatePayment(accessKey: accessKey);
  } else {
  _handlePaymentFailure("Easebuzz initiation failed: ${responseData['message']}");
  }
  } else {
  _handlePaymentFailure("HTTP Error: ${response.statusCode}");
  }
  } catch (e, stack) {
  print('❌ Payment Error: $e');
  print('❌ Stack Trace: $stack');
  _handlePaymentFailure("Network Error: $e");
  } finally {
  setState(() => _loading = false);
  }
  }

  Future<void> _initiatePayment({required String accessKey}) async {
  try {
  setState(() {
  _statusMessage = 'Opening payment gateway...';
  });

  const payMode = "production";

  print('🚀 Calling Easebuzz Plugin:');
  print('  Access Key: $accessKey');
  print('  Pay Mode: $payMode');

  final paymentResponse = await _easebuzz.payWithEasebuzz(accessKey, payMode);

  setState(() {
  _paymentResponse = paymentResponse.toString();
  });

  print('🎯 Payment Gateway Response: $_paymentResponse');
  _handlePaymentResult(_paymentResponse);

  } catch (e) {
  print('❌ Easebuzz Plugin Error: $e');
  _handlePaymentFailure("Easebuzz plugin error: $e");
  }
  }

  void _handlePaymentResult(String paymentResponse) {
  print('🔍 Processing payment result: $paymentResponse');

  try {
  final responseMap = json.decode(paymentResponse);
  final result = responseMap['result']?.toString() ?? '';
  final paymentData = responseMap['payment_response'] ?? {};

  print('📦 Payment Result: $result');
  print('📦 Payment Data: $paymentData');

  switch (result) {
  case "payment_successfull":
  final txnId = paymentData['txnid']?.toString() ?? '';
  final easepayid = paymentData['easepayid']?.toString() ?? '';

  PaymentDetails.easePayId = easepayid;
  PaymentDetails.merchantRefundId = "${PaymentDetails.transactionId}$easepayid";
  PaymentDetails.isPaymentDone = true;
  PaymentDetails.paymentResultCode = 1;

  print('✅ Payment Successful!');
  print('  TxnId: $txnId');
  print('  EasePayId: $easepayid');
  print('  MerchantRefundId: ${PaymentDetails.merchantRefundId}');

  // ✅ SHOW SUCCESS ANIMATION
  _showPaymentSuccess();

  // Call block token with payment details
  _blockToken(
  transactionId: PaymentDetails.transactionId,
  easePayId: easepayid,
  amount: PaymentDetails.totalFee,
  );
  break;

  case "payment_failed":
  _showPaymentFailed();
  PaymentDetails.paymentResultCode = 2;
  PaymentDetails.isRecheckStarted = true;
  _updatePaymentFailure("payment_failed");
  _callRecheckPayment();
  break;

  case "back_pressed":
  case "user_cancelled":
  _showPaymentFailed();
  _showToast("Payment Cancelled");
  PaymentDetails.paymentResultCode = 2;
  _updatePaymentFailure("user_cancelled");
  break;

  case "error_server_error":
  _showPaymentFailed();
  PaymentDetails.paymentResultCode = 2;
  PaymentDetails.isRecheckStarted = true;
  _updatePaymentFailure("error_server_error");
  _callRecheckPayment();
  break;

  default:
  _showPaymentFailed();
  PaymentDetails.paymentResultCode = 2;
  _updatePaymentFailure("Unrecognized result: $result");
  break;
  }
  } catch (e) {
  print('❌ Error parsing payment result: $e');
  _handlePaymentFailure("Error parsing payment result: $e");
  }
  }

  // ✅ ADD THESE ANIMATION METHODS
  void _showPaymentSuccess() {
  setState(() {
  _paymentStatus = PaymentStatus.success;
  _statusMessage = 'Payment Successful!';
  });
  }

  void _showPaymentFailed() {
  setState(() {
  _paymentStatus = PaymentStatus.failed;
  _statusMessage = 'Payment Failed';
  });
  }

  // ✅ UPDATED BUILD METHOD WITH ANIMATIONS
  @override
  Widget build(BuildContext context) {
  return Scaffold(
  appBar: AppBar(
  title: const Text("Pay to Book"),
  leading: IconButton(
  icon: const Icon(Icons.home),
  onPressed: () => Navigator.of(context).pop(),
  ),
  ),
  body: _loading
  ? _buildLoadingUI()
      : _buildPaymentStatusUI(),
  );
  }

  Widget _buildLoadingUI() {
  return const Center(
  child: Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
  CircularProgressIndicator(),
  SizedBox(height: 20),
  Text(
  'Processing Payment...',
  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
  ),
  ],
  ),
  );
  }

  Widget _buildPaymentStatusUI() {
  return Center(
  child: Column(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
  // ✅ ANIMATION BASED ON PAYMENT STATUS
  _buildAnimation(),
  const SizedBox(height: 24),

  // ✅ STATUS MESSAGE
  Padding(
  padding: const EdgeInsets.symmetric(horizontal: 24.0),
  child: Text(
  _statusMessage,
  textAlign: TextAlign.center,
  style: TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w600,
  color: _getStatusColor(),
  ),
  ),
  ),

  // const SizedBox(height: 16),
  //
  // // ✅ ADDITIONAL MESSAGE
  // if (_paymentResponse.isNotEmpty && _paymentStatus != PaymentStatus.processing)
  // Padding(
  // padding: const EdgeInsets.symmetric(horizontal: 24.0),
  // child: Text(
  // _paymentResponse,
  // textAlign: TextAlign.center,
  // style: const TextStyle(
  // fontSize: 14,
  // color: Colors.grey,
  // ),
  // ),
  // ),

  const SizedBox(height: 32),

  // ✅ ACTION BUTTONS
  if (_paymentStatus == PaymentStatus.failed)
  ElevatedButton(
  onPressed: _makeAPICall,
  child: const Text("Retry Payment"),
  ),

  if (_paymentStatus == PaymentStatus.success)
  ElevatedButton(
  onPressed: _navigateToSuccessScreen,
  child: const Text("Continue"),
  ),
  ],
  ),
  );

  }

  // ✅ ANIMATION WIDGET
  Widget _buildAnimation() {
  switch (_paymentStatus) {
  case PaymentStatus.processing:
  return SizedBox(
  width: 120,
  height: 120,
  child: Lottie.asset(
  'assets/animations/loading.json', // Add your loading animation
  fit: BoxFit.contain,
  ),
  );
  case PaymentStatus.success:
  return SizedBox(
  width: 150,
  height: 150,
  child: Lottie.asset(
  'assets/animations/success.json', // Add your success animation
  fit: BoxFit.contain,
  repeat: false,
  ),
  );
  case PaymentStatus.failed:
  return SizedBox(
  width: 150,
  height: 150,
  child: Lottie.asset(
  'assets/animations/error.json', // Add your error animation
  fit: BoxFit.contain,
  repeat: false,
  ),
  );
  }
  }

  // ✅ COLOR BASED ON STATUS
  Color _getStatusColor() {
  switch (_paymentStatus) {
  case PaymentStatus.processing:
  return Colors.blue;
  case PaymentStatus.success:
  return Colors.green;
  case PaymentStatus.failed:
  return Colors.red;
  }
  }

  // ✅ ALTERNATIVE: USING ICONS IF NO LOTTIE ANIMATIONS
  Widget _buildAnimationIcons() {
  switch (_paymentStatus) {
  case PaymentStatus.processing:
  return const SizedBox(
  width: 120,
  height: 120,
  child: CircularProgressIndicator(
  strokeWidth: 6,
  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
  ),
  );
  case PaymentStatus.success:
  return Container(
  width: 120,
  height: 120,
  decoration: BoxDecoration(
  color: Colors.green.shade50,
  shape: BoxShape.circle,
  border: Border.all(color: Colors.green, width: 4),
  ),
  child: const Icon(
  Icons.check,
  size: 60,
  color: Colors.green,
  ),
  );
  case PaymentStatus.failed:
  return Container(
  width: 120,
  height: 120,
  decoration: BoxDecoration(
  color: Colors.red.shade50,
  shape: BoxShape.circle,
  border: Border.all(color: Colors.red, width: 4),
  ),
  child: const Icon(
  Icons.close,
  size: 60,
  color: Colors.red,
  ),
  );
  }
  }

  // Rest of your methods remain the same...
  Future<void> _blockToken({
  required String transactionId,
  required String easePayId,
  required String amount,
  }) async {
  try {
  print('🔒 [Payment] Blocking Token...');
  print('  Token ID: ${BookingData.bookingId}');
  print('  Transaction ID: $transactionId');
  print('  EasePay ID: $easePayId');
  print('  Amount: $amount');

  final response = await _api.blockToken(
  tokenId: int.tryParse(BookingData.bookingId)!,
  tokenVersion: 1,
  transactionId: transactionId,
  easePayId: easePayId,
  merchantRefundId: "$transactionId$easePayId",
  amount: amount,
  );

  print('📦 [Payment] Block Token Response Received');
  print('  Response Data: $response');

  BlockTokenResponse blockResponse;

  if (response is Map<String, dynamic>) {
  blockResponse = BlockTokenResponse.fromJson(response);
  } else {
  final responseMap = json.decode(response.toString());
  blockResponse = BlockTokenResponse.fromJson(responseMap);
  }

  if (blockResponse.code == 200) {
  print('🎉 [Payment] Token blocked successfully!');
  _navigateToSuccessScreen();
  } else {
  final errorMessage = blockResponse.message.isNotEmpty
  ? blockResponse.message
      : "Block token failed with code: ${blockResponse.code}";
  await _updatePaymentFailure("Block token failed: $errorMessage");
  }
  } catch (e, stack) {
  print('❌ [Payment] Block Token Error: $e');
  await _updatePaymentFailure("Block token error: $e");
  }
  }

  Future<void> _callRecheckPayment() async {
  // Your existing implementation
  }

  String _generateSHA512Hash(String data) {
  try {
  final bytes = utf8.encode(data);
  final digest = sha512.convert(bytes);
  return digest.toString();
  } catch (e) {
  print("Error generating hash: $e");
  return "";
  }
  }

  void _showToast(String message) {
  ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text(message)),
  );
  }

  void _handlePaymentFailure(String message) {
  _updatePaymentFailure(message);
  _showPaymentFailed();
  setState(() {
  _paymentResponse = message;
  });
  }

  Future<void> _updatePaymentFailure(String remarks) async {
  try {
  await _api.updatePaymentFailed(
  tokenId: BookingData.selectedToken!.tokenId,
  remarks: remarks,
  );
  print('📝 Payment failure updated: $remarks');
  } catch (e) {
  print('❌ Failed to update payment status: $e');
  }
  }

  void _navigateToSuccessScreen() {
  Navigator.of(context).pop(true);
  }
}

// Models (keep your existing models)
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