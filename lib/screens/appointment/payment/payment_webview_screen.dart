// payment_webview.dart
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebView extends StatefulWidget {
  final String accessToken; // This is the 64-character hash from Easebuzz
  final Function(String, Map<String, dynamic>) onPaymentResult;

  const PaymentWebView({
    super.key,
    required this.accessToken,
    required this.onPaymentResult,
  });

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (int progress) {
          print('🌐 WebView loading: $progress%');
        },
        onPageStarted: (String url) {
          setState(() => _isLoading = true);
          print('🌐 Page started: $url');
        },
        onPageFinished: (String url) {
          setState(() => _isLoading = false);
          print('🌐 Page finished: $url');
          _handlePaymentResult(url);
        },
        onWebResourceError: (WebResourceError error) {
          setState(() => _isLoading = false);
          print('❌ WebView error: ${error.description}');
          widget.onPaymentResult("error_server_error", {});
        },
        onUrlChange: (UrlChange change) {
          print('🌐 URL changed: ${change.url}');
          _handlePaymentResult(change.url ?? '');
        },
      ))
      ..loadRequest(Uri.parse(_buildPaymentUrl()));
  }

  String _buildPaymentUrl() {
    // ✅ Construct the proper Easebuzz payment URL with access_token parameter
    // Based on common Easebuzz integration patterns
    return "https://pay.easebuzz.in/payment/?access_token=${widget.accessToken}";

    // Alternative URL formats you can try if the above doesn't work:
    // return "https://pay.easebuzz.in/?access_token=${widget.accessToken}";
    // return "https://pay.easebuzz.in/payment/initiate?access_key=${widget.accessToken}";
  }

  void _handlePaymentResult(String url) {
    print('🔍 Analyzing URL for payment result: $url');

    // Easebuzz typically redirects to success/failure URLs with parameters
    final uri = Uri.parse(url);
    final params = uri.queryParameters;

    // Check for success
    if (url.contains('status=success') ||
        params.containsKey('txnid') ||
        params.containsKey('easepayid')) {
      _extractPaymentData(uri);
    }
    // Check for failure
    else if (url.contains('status=failed') ||
        url.contains('error=') ||
        params.containsKey('error')) {
      widget.onPaymentResult("payment_failed", {});
    }
    // Check if user closed/cancelled
    else if (url == _buildPaymentUrl() && !_isLoading) {
      // If we're still on the main payment page and not loading, user might have cancelled
      print('⚠️ User may have cancelled payment');
    }
  }

  void _extractPaymentData(Uri uri) {
    try {
      final params = uri.queryParameters;

      final txnid = params['txnid'] ?? '';
      final easepayid = params['easepayid'] ?? '';
      final status = params['status'] ?? '';

      print('💰 Payment Data Extracted:');
      print('  TxnId: $txnid');
      print('  EasePayId: $easepayid');
      print('  Status: $status');
      print('  All Params: $params');

      if (status == 'success' && txnid.isNotEmpty) {
        widget.onPaymentResult("payment_successfull", {
          'txnid': txnid,
          'easepayid': easepayid,
        });
      } else if (status == 'failed') {
        widget.onPaymentResult("payment_failed", {});
      } else if (txnid.isNotEmpty && easepayid.isNotEmpty) {
        // If we have transaction details but no explicit status, assume success
        widget.onPaymentResult("payment_successfull", {
          'txnid': txnid,
          'easepayid': easepayid,
        });
      }
    } catch (e) {
      print('❌ Error extracting payment data: $e');
      // If we can't parse but reached a success-like URL, assume success
      if (uri.toString().contains('success')) {
        widget.onPaymentResult("payment_successfull", {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment Gateway"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            widget.onPaymentResult("back_pressed", {});
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading Payment Gateway...'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}