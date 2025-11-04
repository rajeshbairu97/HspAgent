import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';

class InsuranceScreen extends StatefulWidget {
  const InsuranceScreen({super.key});

  @override
  State<InsuranceScreen> createState() => _InsuranceScreenState();
}

class _InsuranceScreenState extends State<InsuranceScreen> {
  final List<Insurance> _insuranceList = [];
  bool _isLoading = true;
  int _apiRetryCount = 0;

  @override
  void initState() {
    super.initState();
    _setStatusBarColor();
    _getInsurance();
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    super.dispose();
  }

  void _setStatusBarColor() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Color(0xFF009869),
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            // Content
            Expanded(
              child: _isLoading
                  ? _buildLoadingIndicator()
                  : _insuranceList.isEmpty
                  ? _buildEmptyState()
                  : _buildInsuranceList(),
            ),
          ],
        ),
      ),
    );
  }


  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Insurance',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      backgroundColor: Colors.teal,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }

  // App Bar Widget
  Widget _buildAppBarOld() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF009869), Color(0xFF40b793)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          // Back Button
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          const SizedBox(width: 12),
          // Title
          const Text(
            "Insurance",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Loading Indicator
  Widget _buildLoadingIndicator() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF009869)),
      ),
    );
  }

  // Empty State
  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        "No Insurance Plans Found",
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey,
        ),
      ),
    );
  }

  // Insurance List without index parameter
  Widget _buildInsuranceList() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _insuranceList.length,
      itemBuilder: (context, index) {
        return InsuranceCard(
          insurance: _insuranceList[index],
        );
      },
    );
  }

  // API Call to Get Insurance
  Future<void> _getInsurance() async {
    print('🔹 [InsuranceScreen] Getting insurance plans');

    try {
      setState(() {
        _isLoading = true;
      });

      final response = await http.get(
        Uri.parse('http://saycure.bluefoxsystems.biz/tchAPI/getInsurancePlans.php'),
      );

      print('✅ [InsuranceScreen] Insurance API completed. Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Handle BOM/UTF-8 issues
        String responseBody = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        print('🔍 [InsuranceScreen] Raw response: $responseBody');

        try {
          final Map<String, dynamic> data = json.decode(responseBody);
          final insuranceResponse = InsuranceResponse.fromJson(data);

          print('📊 [InsuranceScreen] Response code: ${insuranceResponse.code}');
          print('📊 [InsuranceScreen] Insurance plans count: ${insuranceResponse.insurancePlansList.length}');

          if (insuranceResponse.code == 200) {
            if (insuranceResponse.insurancePlansList.isNotEmpty) {
              setState(() {
                _insuranceList.clear();
                _insuranceList.addAll(insuranceResponse.insurancePlansList);
                _isLoading = false;
              });
              print('✅ [InsuranceScreen] Successfully loaded ${_insuranceList.length} insurance plans');
            } else {
              print('ℹ️ [InsuranceScreen] No insurance plans found');
              setState(() {
                _isLoading = false;
              });
              _showSnackBar('No Insurance Plans Found');
            }
          } else if (insuranceResponse.code == 195) {
            _retryGetInsurance();
          } else {
            setState(() {
              _isLoading = false;
            });
            _showSnackBar('Unexpected response from server');
          }
        } catch (e) {
          print('❌ [InsuranceScreen] Error parsing insurance JSON: $e');
          setState(() {
            _isLoading = false;
          });
          _showSnackBar('Error parsing insurance data');
        }
      } else {
        print('❌ [InsuranceScreen] API error: ${response.statusCode}');
        setState(() {
          _isLoading = false;
        });
        _showSnackBar('Network error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [InsuranceScreen] Error getting insurance plans: $e');
      _showSnackBar('Error loading insurance plans');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Retry Logic
  void _retryGetInsurance() {
    if (_apiRetryCount < 3) {
      _apiRetryCount++;
      print('🔄 [InsuranceScreen] Retrying insurance API ($_apiRetryCount/3)');
      _getInsurance();
    } else {
      print('❌ [InsuranceScreen] Max retries reached for insurance');
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Server is taking longer than expected');
    }
  }

  // Snackbar Utility
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

// Insurance Card Widget
// Insurance Card Widget without animations
class InsuranceCard extends StatelessWidget {
  final Insurance insurance;

  const InsuranceCard({
    super.key,
    required this.insurance,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      child: Container(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            // Insurance Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.medical_services,
                size: 24,
                color: Colors.grey,
              ),
            ),
            const SizedBox(width: 12),
            // Insurance Company Name
            Expanded(
              child: Text(
                insurance.companyName,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// Data Models
class InsuranceResponse {
  final int code;
  final List<Insurance> insurancePlansList;

  InsuranceResponse({
    this.code = 195,
    this.insurancePlansList = const [],
  });

  factory InsuranceResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = json['InsurancePlansList'] ?? [];
    print('🔍 [InsuranceResponse] Raw list from JSON: $list');

    return InsuranceResponse(
      code: _parseInt(json['code']) ?? 195,
      insurancePlansList: list.map((item) {
        print('🔍 [InsuranceResponse] Parsing item: $item');
        return Insurance.fromJson(item);
      }).toList(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class Insurance {
  final int planId;
  final String companyName;

  Insurance({
    this.planId = -1,
    this.companyName = "",
  });

  factory Insurance.fromJson(Map<String, dynamic> json) {
    return Insurance(
      planId: _parseInt(json['PlanId']) ?? -1,
      companyName: json['CompanyName'] as String? ?? "",
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  @override
  String toString() {
    return 'Insurance{planId: $planId, companyName: $companyName}';
  }
}