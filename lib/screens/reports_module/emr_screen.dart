import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EMRScreen extends StatefulWidget {
  const EMRScreen({Key? key}) : super(key: key);

  @override
  State<EMRScreen> createState() => _EMRScreenState();
}

class _EMRScreenState extends State<EMRScreen> {
  final List<EMRDetails> _emrList = [];
  bool _isLoading = true;
  bool _showEmptyState = false;
  int _retryCount = 0;

  // API Base URL
  static const String _baseUrl = 'http://saycure.bluefoxsystems.biz/tchAPI/';

  @override
  void initState() {
    super.initState();
    _getEMRDetails();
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
        'EMR',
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

    return _buildEMRList();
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
                Icons.medical_services,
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

  Widget _buildEMRList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _emrList.length,
      itemBuilder: (context, index) {
        return _buildEMRItem(_emrList[index], index);
      },
    );
  }

  Widget _buildEMRItem(EMRDetails emr, int index) {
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
                  // IP No
                  Expanded(
                    child: Row(
                      children: [
                        const Text(
                          'IPNO',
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
                          emr.ipNo,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Discharge Date
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text(
                          'Discharge Date',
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
                          _getFormattedDate(emr.dischargeDate),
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

            // Doctor Name and View Button Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  // Doctor Name
                  Expanded(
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
                        Expanded(
                          child: Text(
                            emr.doctorName,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // View Button
                  Container(
                    margin: const EdgeInsets.only(left: 12),
                    child: ElevatedButton(
                      onPressed: () => _viewEMR(emr),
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
                ],
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  String _getFormattedDate(String dateString) {
    // Extract first 11 characters as in Kotlin (trimmedString)
    if (dateString.length >= 11) {
      return dateString.substring(0, 11);
    }
    return dateString;
  }

  Future<void> _getEMRDetails() async {
    print('🔹 [EMRScreen] Fetching EMR details');

    setState(() {
      _isLoading = true;
      _showEmptyState = false;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userRegNo = prefs.getString('regNo') ?? '0';

      if (userRegNo == '0') {
        print('⚠️ [EMRScreen] No user registration number found');
        setState(() {
          _isLoading = false;
          _showEmptyState = true;
        });
        return;
      }

      final response = await _makeApiCallWithRetry(userRegNo);
      final cleanedResponse = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');

      print('🔍 [EMRScreen] Raw API response: $cleanedResponse');

      final jsonResponse = json.decode(cleanedResponse);
      final emrResponse = EMRResponse.fromJson(jsonResponse);

      print('📊 [EMRScreen] API response code: ${emrResponse.code}');

      if (emrResponse.code == 200) {
        if (emrResponse.emrDetailsList.isNotEmpty) {
          print('✅ [EMRScreen] EMR records loaded successfully. Count: ${emrResponse.emrDetailsList.length}');
          setState(() {
            _emrList.clear();
            _emrList.addAll(emrResponse.emrDetailsList);
            _isLoading = false;
            _showEmptyState = false;
          });
        } else {
          print('⚠️ [EMRScreen] No EMR records found');
          setState(() {
            _isLoading = false;
            _showEmptyState = true;
          });
        }
      } else if (emrResponse.code == 195) {
        print('🔄 [EMRScreen] Retry required, code: 195');
        _handleRetry(userRegNo);
      } else {
        print('❌ [EMRScreen] API call failed with code: ${emrResponse.code}');
        _showSnackBar('Failed to load EMR records');
        setState(() {
          _isLoading = false;
          _showEmptyState = true;
        });
      }
    } catch (e) {
      print('❌ [EMRScreen] Error fetching EMR records: $e');
      _showSnackBar('Failed to load EMR records');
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
        print('🔹 [EMRScreen] API call attempt $attempt');

        final response = await http.post(
          Uri.parse('${_baseUrl}getEMRDetails.php'),
          body: {
            'RegNo': regNo,
          },
        );

        print('📊 [EMRScreen] API response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          return response;
        }

        print('❌ [EMRScreen] API call failed with status: ${response.statusCode}');
      } catch (e) {
        print('❌ [EMRScreen] API call error on attempt $attempt: $e');
      }

      if (attempt < maxRetries) {
        print('🔄 [EMRScreen] Retrying in 2 seconds...');
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    throw Exception('Failed to fetch EMR records after $maxRetries attempts');
  }

  void _handleRetry(String regNo) {
    if (_retryCount < 3) {
      print('🔄 [EMRScreen] Retrying EMR fetch, attempt: ${_retryCount + 1}');
      _retryCount++;
      _getEMRDetails();
    } else {
      print('❌ [EMRScreen] Max retry attempts reached');
      _showSnackBar('Server Taking Longer Time');
      setState(() {
        _isLoading = false;
        _showEmptyState = true;
      });
    }
  }

  void _viewEMR(EMRDetails emr) {
    print('🔹 [EMRScreen] Viewing EMR: ${emr.ipNo}');

    // Store the selected EMR for the next screen
    // You can use Provider, Navigator arguments, or a singleton pattern
    // For now, we'll navigate to a placeholder screen
    _navigateToEMRDetail(emr);
  }

  void _navigateToEMRDetail(EMRDetails emr) {
    // Placeholder for navigation to EMR detail screen
    // You'll implement this when you share the next screen logic
    print('🔹 [EMRScreen] Navigating to EMR detail for: ${emr.ipNo}');

    // Example navigation (replace with your actual screen)
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => EMRDetailScreen(emr: emr),
    //   ),
    // );

    _showSnackBar('Opening EMR: ${emr.ipNo}');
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
class EMRResponse {
  final int code;
  final List<EMRDetails> emrDetailsList;

  EMRResponse({
    required this.code,
    required this.emrDetailsList,
  });

  factory EMRResponse.fromJson(Map<String, dynamic> json) {
    return EMRResponse(
      code: _parseInt(json['code']),
      emrDetailsList: (json['EMRDetaislList'] as List? ?? [])
          .map((item) => EMRDetails.fromJson(item))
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

class EMRDetails {
  final int recordId;
  final String pdfId;
  final String dischargeDate;
  final String ipNo;
  final String regNo;
  final String doctorName;

  EMRDetails({
    required this.recordId,
    required this.pdfId,
    required this.dischargeDate,
    required this.ipNo,
    required this.regNo,
    required this.doctorName,
  });

  factory EMRDetails.fromJson(Map<String, dynamic> json) {
    return EMRDetails(
      recordId: _parseInt(json['RecordId']),
      pdfId: _parseString(json['PDFId']),
      dischargeDate: _parseString(json['DischargeDate']),
      ipNo: _parseString(json['IPNo']),
      regNo: _parseString(json['RegNo']),
      doctorName: _parseString(json['DoctorName']),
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