import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({Key? key}) : super(key: key);

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final List<BillDetails> _billsList = [];
  bool _isLoading = true;
  bool _showEmptyState = false;
  int _retryCount = 0;

  // API Base URL
  static const String _baseUrl = 'http://saycure.bluefoxsystems.biz/tchAPI/';

  @override
  void initState() {
    super.initState();
    _getBillDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf5f5f5),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Bills',
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, size: 32),
        onPressed: () => Navigator.of(context).pop(),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF009869),
              Color(0xFF40b793),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingIndicator();
    }

    if (_showEmptyState) {
      return _buildEmptyState();
    }

    return _buildBillsList();
  }

  Widget _buildLoadingIndicator() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF009869)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/medicine.png',
            width: 160,
            height: 160,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.receipt_long,
                size: 160,
                color: Colors.grey,
              );
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Sorry! No Matching Records Found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _billsList.length,
      itemBuilder: (context, index) {
        return _buildBillItem(_billsList[index], index);
      },
    );
  }

  Widget _buildBillItem(BillDetails bill, int index) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(
          children: [
            // Token Details Section
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFf0f0f0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  // Bill No
                  Expanded(
                    child: Row(
                      children: [
                        const Text(
                          'Bill No',
                          style: TextStyle(
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          ':',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          bill.billNo.toString(),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bill Date
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text(
                          'Bill Date',
                          style: TextStyle(
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          ':',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          bill.billDate,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Bill Type
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Text(
                    'Bill Type',
                    style: TextStyle(
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    ':',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    bill.billType,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Doctor Name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Text(
                    'Doctor Name',
                    style: TextStyle(
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    ':',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    bill.doctorName,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Paid Amount
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Text(
                    'Paid Amount',
                    style: TextStyle(
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    ':',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Rs. ${bill.paidAmount}',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // View Button
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                child: ElevatedButton(
                  onPressed: () => _viewBill(bill),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF009869),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'View',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getBillDetails() async {
    print('🔹 [BillsScreen] Fetching bill details');

    setState(() {
      _isLoading = true;
      _showEmptyState = false;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userRegNo = prefs.getString('regNo') ?? '0';

      print('🔍 [BillsScreen] User RegNo: $userRegNo');

      if (userRegNo == '0') {
        print('⚠️ [BillsScreen] No user registration number found');
        setState(() {
          _isLoading = false;
          _showEmptyState = true;
        });
        return;
      }

      final response = await _makeApiCallWithRetry(userRegNo);
      final cleanedResponse = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');

      print('🔍 [BillsScreen] Raw API response: $cleanedResponse');

      final jsonResponse = json.decode(cleanedResponse);
      final billsResponse = BillsResponse.fromJson(jsonResponse);

      print('📊 [BillsScreen] API response code: ${billsResponse.code}');

      if (billsResponse.code == 200) {
        if (billsResponse.billDetailsList.isNotEmpty) {
          print('✅ [BillsScreen] Bills loaded successfully. Count: ${billsResponse.billDetailsList.length}');
          setState(() {
            _billsList.clear();
            _billsList.addAll(billsResponse.billDetailsList);
            _isLoading = false;
            _showEmptyState = false;
          });
        } else {
          print('⚠️ [BillsScreen] No bills found');
          setState(() {
            _isLoading = false;
            _showEmptyState = true;
          });
        }
      } else if (billsResponse.code == 195) {
        print('🔄 [BillsScreen] Retry required, code: 195');
        _handleRetry(userRegNo);
      } else {
        print('❌ [BillsScreen] API call failed with code: ${billsResponse.code}');
        _showSnackBar('Failed to load bills');
        setState(() {
          _isLoading = false;
          _showEmptyState = true;
        });
      }
    } catch (e) {
      print('❌ [BillsScreen] Error fetching bills: $e');
      _showSnackBar('Failed to load bills');
      setState(() {
        _isLoading = false;
        _showEmptyState = true;
      });
    }
  }

  Future<http.Response> _makeApiCallWithRetry(String regNo) async {
    const maxRetries = 3;

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        print('🔹 [BillsScreen] API call attempt $attempt');

        final response = await http.post(
          Uri.parse('${_baseUrl}getBillDetailsOfUser.php'),
          body: {
            'RegNo': regNo,
          },
        );

        print('📊 [BillsScreen] API response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          return response;
        }

        print('❌ [BillsScreen] API call failed with status: ${response.statusCode}');
      } catch (e) {
        print('❌ [BillsScreen] API call error on attempt $attempt: $e');
      }

      if (attempt < maxRetries) {
        print('🔄 [BillsScreen] Retrying in 2 seconds...');
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    throw Exception('Failed to fetch bills after $maxRetries attempts');
  }

  void _handleRetry(String regNo) {
    if (_retryCount < 3) {
      print('🔄 [BillsScreen] Retrying bills fetch, attempt: ${_retryCount + 1}');
      _retryCount++;
      _getBillDetails();
    } else {
      print('❌ [BillsScreen] Max retry attempts reached');
      _showSnackBar('Server Taking Longer Time');
      setState(() {
        _isLoading = false;
        _showEmptyState = true;
      });
    }
  }

  void _viewBill(BillDetails bill) {
    print('🔹 [BillsScreen] Viewing bill: ${bill.billNo}');

    // Store the selected bill for the next screen
    // You can use Provider, Navigator arguments, or a singleton pattern
    // For now, we'll navigate to a placeholder screen
    _navigateToBillDetail(bill);
  }

  void _navigateToBillDetail(BillDetails bill) {
    // Placeholder for navigation to bill detail screen
    // You'll implement this when you share the next screen logic
    print('🔹 [BillsScreen] Navigating to bill detail for: ${bill.billNo}');

    // Example navigation (replace with your actual screen)
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => BillDetailScreen(bill: bill),
    //   ),
    // );

    _showSnackBar('Opening bill: ${bill.billNo}');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.contains('Failed') ? Colors.red : const Color(0xFF009869),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

// Data Models
class BillsResponse {
  final int code;
  final List<BillDetails> billDetailsList;

  BillsResponse({
    required this.code,
    required this.billDetailsList,
  });

  factory BillsResponse.fromJson(Map<String, dynamic> json) {
    return BillsResponse(
      code: _parseInt(json['code']),
      billDetailsList: (json['BillDetaislList'] as List? ?? [])
          .map((item) => BillDetails.fromJson(item))
          .toList(),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 195;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 195;
    return 195;
  }
}

class BillDetails {
  final int billId;
  final String pdfId;
  final String billDate;
  final int billNo;
  final String regNo;
  final String billType;
  final String doctorName;
  final String paidAmount;

  BillDetails({
    required this.billId,
    required this.pdfId,
    required this.billDate,
    required this.billNo,
    required this.regNo,
    required this.billType,
    required this.doctorName,
    required this.paidAmount,
  });

  factory BillDetails.fromJson(Map<String, dynamic> json) {
    return BillDetails(
      billId: _parseInt(json['BillId']),
      pdfId: _parseString(json['PDFId']),
      billDate: _parseString(json['BillDate']),
      billNo: _parseInt(json['BillNo']),
      regNo: _parseString(json['RegNo']),
      billType: _parseString(json['BillType']),
      doctorName: _parseString(json['DoctorName']),
      paidAmount: _parseString(json['PaidAmount']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}