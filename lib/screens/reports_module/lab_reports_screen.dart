import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LabReportsScreen extends StatefulWidget {
  const LabReportsScreen({Key? key}) : super(key: key);

  @override
  State<LabReportsScreen> createState() => _LabReportsScreenState();
}

class _LabReportsScreenState extends State<LabReportsScreen> {
  final List<LabReportDetails> _labReportsList = [];
  bool _isLoading = true;
  bool _showEmptyState = false;
  int _retryCount = 0;

  // API Base URL
  static const String _baseUrl = 'http://saycure.bluefoxsystems.biz/tchAPI/';

  @override
  void initState() {
    super.initState();
    _getLabReports();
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
        'Lab Reports',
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

    return _buildLabReportsList();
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
            'assets/images/medicine.png', // You'll need to add this asset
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

  Widget _buildLabReportsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _labReportsList.length,
      itemBuilder: (context, index) {
        return _buildLabReportItem(_labReportsList[index], index);
      },
    );
  }

  Widget _buildLabReportItem(LabReportDetails labReport, int index) {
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
                  // Lab ID
                  Expanded(
                    child: Row(
                      children: [
                        const Text(
                          'Lab Id',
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
                          labReport.labId,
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
                          labReport.registrationDate,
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
                    labReport.doctorName,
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

            // Net Amount
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Text(
                    'Net Amount',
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
                    'Rs. ${labReport.netAmount}',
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
                  onPressed: () => _viewLabReport(labReport),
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

  Future<void> _getLabReports() async {
    print('🔹 [LabReportsScreen] Fetching lab reports');

    setState(() {
      _isLoading = true;
      _showEmptyState = false;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userRegNo = prefs.getString('regNo') ?? '0';
      // final userRegNo = "H24-28"; Testing Report

      if (userRegNo == '0') {
        print('⚠️ [LabReportsScreen] No user registration number found');
        setState(() {
          _isLoading = false;
          _showEmptyState = true;
        });
        return;
      }

      print('Fetching Lab Reports of $userRegNo');


      final response = await _makeApiCallWithRetry(userRegNo);
      final cleanedResponse = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');

      print('🔍 [LabReportsScreen] Raw API response: $cleanedResponse');

      final jsonResponse = json.decode(cleanedResponse);
      final labResponse = LabDetailsResponse.fromJson(jsonResponse);

      print('📊 [LabReportsScreen] API response code: ${labResponse.code}');

      if (labResponse.code == 200) {
        if (labResponse.labDetailsList.isNotEmpty) {
          print('✅ [LabReportsScreen] Lab reports loaded successfully. Count: ${labResponse.labDetailsList.length}');
          setState(() {
            _labReportsList.clear();
            _labReportsList.addAll(labResponse.labDetailsList);
            _isLoading = false;
            _showEmptyState = false;
          });
        } else {
          print('⚠️ [LabReportsScreen] No lab reports found');
          setState(() {
            _isLoading = false;
            _showEmptyState = true;
          });
        }
      } else if (labResponse.code == 195) {
        print('🔄 [LabReportsScreen] Retry required, code: 195');
        _handleRetry(userRegNo);
      } else {
        print('❌ [LabReportsScreen] API call failed with code: ${labResponse.code}');
        _showSnackBar('Failed to load lab reports');
        setState(() {
          _isLoading = false;
          _showEmptyState = true;
        });
      }
    } catch (e) {
      print('❌ [LabReportsScreen] Error fetching lab reports: $e');
      _showSnackBar('Failed to load lab reports');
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
        print('🔹 [LabReportsScreen] API call attempt $attempt');

        final response = await http.post(
          Uri.parse('${_baseUrl}getLabReportsOfUser.php'),
          body: {
            'RegNo': regNo,
          },
        );

        print('📊 [LabReportsScreen] API response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          return response;
        }

        print('❌ [LabReportsScreen] API call failed with status: ${response.statusCode}');
      } catch (e) {
        print('❌ [LabReportsScreen] API call error on attempt $attempt: $e');
      }

      if (attempt < maxRetries) {
        print('🔄 [LabReportsScreen] Retrying in 2 seconds...');
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    throw Exception('Failed to fetch lab reports after $maxRetries attempts');
  }

  void _handleRetry(String regNo) {
    if (_retryCount < 3) {
      print('🔄 [LabReportsScreen] Retrying lab reports fetch, attempt: ${_retryCount + 1}');
      _retryCount++;
      _getLabReports();
    } else {
      print('❌ [LabReportsScreen] Max retry attempts reached');
      _showSnackBar('Server Taking Longer Time');
      setState(() {
        _isLoading = false;
        _showEmptyState = true;
      });
    }
  }

  void _viewLabReport(LabReportDetails labReport) {
    print('🔹 [LabReportsScreen] Viewing lab report: ${labReport.labId}');

    // Store the selected lab report for the next screen
    // You can use Provider, Navigator arguments, or a singleton pattern
    // For now, we'll navigate to a placeholder screen
    _navigateToLabReportDetail(labReport);
  }

  void _navigateToLabReportDetail(LabReportDetails labReport) {
    // Placeholder for navigation to lab report detail screen
    // You'll implement this when you share the next screen logic
    print('🔹 [LabReportsScreen] Navigating to lab report detail for: ${labReport.labId}');

    // Example navigation (replace with your actual screen)
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => LabReportDetailScreen(labReport: labReport),
    //   ),
    // );

    _showSnackBar('Opening lab report: ${labReport.labId}');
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
class LabDetailsResponse {
  final int code;
  final List<LabReportDetails> labDetailsList;

  LabDetailsResponse({
    required this.code,
    required this.labDetailsList,
  });

  factory LabDetailsResponse.fromJson(Map<String, dynamic> json) {
    return LabDetailsResponse(
      code: _parseInt(json['code']),
      labDetailsList: (json['LabDetaislList'] as List? ?? [])
          .map((item) => LabReportDetails.fromJson(item))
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

class LabReportDetails {
  final int recordId;
  final String pdfId;
  final String registrationDate;
  final String labId;
  final String regNo;
  final String doctorName;
  final String netAmount;

  LabReportDetails({
    required this.recordId,
    required this.pdfId,
    required this.registrationDate,
    required this.labId,
    required this.regNo,
    required this.doctorName,
    required this.netAmount,
  });

  factory LabReportDetails.fromJson(Map<String, dynamic> json) {
    return LabReportDetails(
      recordId: _parseInt(json['RecordId']),
      pdfId: _parseString(json['PDFId']),
      registrationDate: _parseString(json['RegistrationDate']),
      labId: _parseString(json['LabID']),
      regNo: _parseString(json['RegNo']),
      doctorName: _parseString(json['DoctorName']),
      netAmount: _parseString(json['NetAmount']),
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