import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:tchapp/themes/colors.dart';

class HealthPlansScreen extends StatefulWidget {
  const HealthPlansScreen({super.key});

  @override
  State<HealthPlansScreen> createState() => _HealthPlansScreenState();
}

class _HealthPlansScreenState extends State<HealthPlansScreen> {
  final List<HealthPlan> _healthPlansList = [];
  final List<HealthPlanDetails> _healthPlanDetailsList = [];
  bool _isLoading = true;
  int _apiRetryCount = 0;
  int _apiRetryDetailsCount = 0;
  int _expandedIndex = -1; // Track which card is expanded


  // Add this method to set status bar color
  @override
  void initState() {
    super.initState();
    _setStatusBarColor();
    _getHealthPlans();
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
                  : _healthPlansList.isEmpty
                  ? _buildEmptyState()
                  : _buildHealthPlansList(),
            ),
          ],
        ),
      ),
    );
  }



  void _setStatusBarColor() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary, // Same as app bar gradient start color
        statusBarIconBrightness: Brightness.dark, // For light icons
        statusBarBrightness: Brightness.dark, // For Android
      ),
    );
  }

// Also add this to restore original status bar when leaving screen
  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // Or your default color
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    super.dispose();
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
            "Health Plans",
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

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Health Plans',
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
        "No Health Plans Found",
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey,
        ),
      ),
    );
  }

  // Health Plans List
  Widget _buildHealthPlansList() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _healthPlansList.length,
      itemBuilder: (context, index) {
        return HealthPlanCard(
          healthPlan: _healthPlansList[index],
          healthPlanDetails: _getPlanDetails(_healthPlansList[index].planId),
          onRegisterPressed: _onRegisterPressed,
          isExpanded: _expandedIndex == index,
          onExpandChanged: (isExpanded) {
            setState(() {
              if (isExpanded) {
                _expandedIndex = index;
              } else {
                _expandedIndex = -1;
              }
            });
          },
        );
      },
    );
  }

  // Get Plan Details for specific plan
  List<HealthPlanDetails> _getPlanDetails(int planId) {
    return _healthPlanDetailsList
        .where((detail) => detail.planId == planId)
        .toList();
  }

  // Register Button Handler
  void _onRegisterPressed(HealthPlan healthPlan) {
    print('🔹 [HealthPlans] Register pressed for: ${healthPlan.healthPlanName}');
    // Navigate to registration screen
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => RegisterHealthPlanScreen(healthPlan: healthPlan),
    //   ),
    // );
    _showSnackBar('Register for ${healthPlan.healthPlanName}');
  }

  // API Calls
  Future<void> _getHealthPlans() async {
    print('🔹 [HealthPlans] Getting health plans');

    try {
      setState(() {
        _isLoading = true;
      });

      final response = await http.get(
        Uri.parse('http://saycure.bluefoxsystems.biz/tchAPI/getHealthPlans.php'),
      );

      print('✅ [HealthPlans] Health plans API completed. Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Handle BOM/UTF-8 issues
        String responseBody = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        print('🔍 [HealthPlans] Raw health plans response: $responseBody');

        try {
          final Map<String, dynamic> data = json.decode(responseBody);
          final healthPlanResponse = HealthPlanResponse.fromJson(data);

          print('📊 [HealthPlans] Response code: ${healthPlanResponse.code}');
          print('📊 [HealthPlans] Plans count: ${healthPlanResponse.healthPlanList.length}');

          if (healthPlanResponse.code == 200) {
            if (healthPlanResponse.healthPlanList.isNotEmpty) {
              setState(() {
                _healthPlansList.clear();
                _healthPlansList.addAll(healthPlanResponse.healthPlanList);
              });
              // Get health plan details after getting plans
              await _getHealthPlanDetails();
            } else {
              print('ℹ️ [HealthPlans] No health plans found');
              setState(() {
                _isLoading = false;
              });
              _showSnackBar('No Health Plans Found');
            }
          } else if (healthPlanResponse.code == 195) {
            _retryGetHealthPlans();
          } else {
            setState(() {
              _isLoading = false;
            });
            _showSnackBar('Unexpected response from server');
          }
        } catch (e) {
          print('❌ [HealthPlans] Error parsing health plans JSON: $e');
          setState(() {
            _isLoading = false;
          });
          _showSnackBar('Error parsing health plans data');
        }
      } else {
        print('❌ [HealthPlans] API error: ${response.statusCode}');
        setState(() {
          _isLoading = false;
        });
        _showSnackBar('Network error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [HealthPlans] Error getting health plans: $e');
      _showSnackBar('Error loading health plans');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getHealthPlanDetails() async {
    print('🔹 [HealthPlans] Getting health plan details');

    try {
      final response = await http.get(
        Uri.parse('http://saycure.bluefoxsystems.biz/tchAPI/getHealthPlanDetails.php'),
      );

      print('✅ [HealthPlans] Health plan details API completed. Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Handle BOM/UTF-8 issues
        String responseBody = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        print('🔍 [HealthPlans] Raw details response: $responseBody');

        try {
          final Map<String, dynamic> data = json.decode(responseBody);
          final healthPlanDetailsResponse = HealthPlanDetailsResponse.fromJson(data);

          print('📊 [HealthPlans] Details response code: ${healthPlanDetailsResponse.code}');
          print('📊 [HealthPlans] Details count: ${healthPlanDetailsResponse.healthPlanDetailsList.length}');

          // Log first few details for debugging
          if (healthPlanDetailsResponse.healthPlanDetailsList.isNotEmpty) {
            for (int i = 0; i < min(3, healthPlanDetailsResponse.healthPlanDetailsList.length); i++) {
              final detail = healthPlanDetailsResponse.healthPlanDetailsList[i];
              print('📋 [HealthPlans] Detail $i: PlanId=${detail.planId}, ServiceName="${detail.serviceName}"');
            }
          }

          if (healthPlanDetailsResponse.code == 200) {
            setState(() {
              _healthPlanDetailsList.clear();
              _healthPlanDetailsList.addAll(healthPlanDetailsResponse.healthPlanDetailsList);
              _isLoading = false;
            });
            print('✅ [HealthPlans] Successfully loaded ${_healthPlansList.length} plans and ${_healthPlanDetailsList.length} details');
          } else if (healthPlanDetailsResponse.code == 195) {
            _retryGetHealthPlanDetails();
          } else {
            setState(() {
              _isLoading = false;
            });
            print('⚠️ [HealthPlans] No details found or unexpected response code');
            _showSnackBar('No Details Found');
          }
        } catch (e) {
          print('❌ [HealthPlans] Error parsing details JSON: $e');
          setState(() {
            _isLoading = false;
          });
          _showSnackBar('Error parsing plan details');
        }
      } else {
        print('❌ [HealthPlans] Details API error: ${response.statusCode}');
        print('🔍 [HealthPlans] Error response: ${response.body}');
        setState(() {
          _isLoading = false;
        });
        _showSnackBar('Network error loading details: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [HealthPlans] Error getting health plan details: $e');
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Error loading plan details: ${e.toString()}');
    }
  }

  // Retry Logic
  void _retryGetHealthPlans() {
    if (_apiRetryCount < 3) {
      _apiRetryCount++;
      print('🔄 [HealthPlans] Retrying health plans API ($_apiRetryCount/3)');
      _getHealthPlans();
    } else {
      print('❌ [HealthPlans] Max retries reached for health plans');
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Server is taking longer than expected');
    }
  }

  void _retryGetHealthPlanDetails() {
    if (_apiRetryDetailsCount < 3) {
      _apiRetryDetailsCount++;
      print('🔄 [HealthPlans] Retrying health plan details API ($_apiRetryDetailsCount/3)');
      _getHealthPlanDetails();
    } else {
      print('❌ [HealthPlans] Max retries reached for health plan details');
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

// Health Plan Card Widget
class HealthPlanCard extends StatefulWidget {
  final HealthPlan healthPlan;
  final List<HealthPlanDetails> healthPlanDetails;
  final Function(HealthPlan) onRegisterPressed;
  final bool isExpanded;
  final Function(bool) onExpandChanged;

  const HealthPlanCard({
    super.key,
    required this.healthPlan,
    required this.healthPlanDetails,
    required this.onRegisterPressed,
    required this.isExpanded,
    required this.onExpandChanged,
  });

  @override
  State<HealthPlanCard> createState() => _HealthPlanCardState();
}

class _HealthPlanCardState extends State<HealthPlanCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Health Plan Title
            const Text(
              "Health Plan Name",
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
            // Health Plan Name
            Text(
              widget.healthPlan.healthPlanName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            // Rate and Details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Rate
                Text(
                  "Rs. ${widget.healthPlan.rate}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                // Details Button
                GestureDetector(
                  onTap: _toggleExpansion,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Details",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 4),
                      AnimatedRotation(
                        duration: const Duration(milliseconds: 300),
                        turns: widget.isExpanded ? 0.25 : 0.75,
                        child: const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Expandable Services Section
            if (widget.isExpanded) _buildServicesSection(),
          ],
        ),
      ),
    );
  }

  // Services Section
  Widget _buildServicesSection() {
    return Column(
      children: [
        const SizedBox(height: 12),
        // Divider
        Container(
          height: 2,
          color: Colors.black,
        ),
        const SizedBox(height: 12),
        // Services List (Nested RecyclerView equivalent)
        if (widget.healthPlanDetails.isNotEmpty)
          HealthPlanServicesList(healthPlanDetails: widget.healthPlanDetails)
        else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              "No services available",
              style: TextStyle(
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        const SizedBox(height: 12),
        // Register Button
        // _buildRegisterButton(),
      ],
    );
  }

  // Register Button
  Widget _buildRegisterButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton(
        onPressed: () => widget.onRegisterPressed(widget.healthPlan),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF009869),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          "Register",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Toggle Expansion
  void _toggleExpansion() {
    final newExpandedState = !widget.isExpanded;
    widget.onExpandChanged(newExpandedState);
  }
}

// Health Plan Services List Widget (Equivalent to HealthPlanServicesAdapter)
class HealthPlanServicesList extends StatelessWidget {
  final List<HealthPlanDetails> healthPlanDetails;

  const HealthPlanServicesList({
    super.key,
    required this.healthPlanDetails,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(), // Disable scrolling inside the list
      shrinkWrap: true, // Important for nested ListView
      itemCount: healthPlanDetails.length,
      itemBuilder: (context, index) {
        return HealthPlanServiceItem(healthPlanDetail: healthPlanDetails[index]);
      },
    );
  }
}

// Health Plan Service Item Widget (Equivalent to HealthPlanServicesAdapterViewHolder)
class HealthPlanServiceItem extends StatelessWidget {
  final HealthPlanDetails healthPlanDetail;

  const HealthPlanServiceItem({
    super.key,
    required this.healthPlanDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bullet point
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 8, right: 12),
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
          ),
          // Service name
          Expanded(
            child: Text(
              healthPlanDetail.serviceName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Data Models
class HealthPlanResponse {
  final int code;
  final List<HealthPlan> healthPlanList;

  HealthPlanResponse({
    this.code = 195,
    this.healthPlanList = const [],
  });

  factory HealthPlanResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = json['HealthPlanList'] ?? [];
    print('🔍 [HealthPlanResponse] Raw list from JSON: $list');

    return HealthPlanResponse(
      code: _parseInt(json['code']) ?? 195,
      healthPlanList: list.map((item) {
        print('🔍 [HealthPlanResponse] Parsing item: $item');
        return HealthPlan.fromJson(item);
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

class HealthPlan {
  final int planId;
  final String healthPlanName;
  final String rate;

  HealthPlan({
    this.planId = -1,
    this.healthPlanName = "",
    this.rate = "",
  });

  factory HealthPlan.fromJson(Map<String, dynamic> json) {
    return HealthPlan(
      planId: _parseInt(json['PlanId']) ?? -1,
      healthPlanName: json['HealthPlanName'] as String? ?? "",
      rate: json['Rate'] as String? ?? "",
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
    return 'HealthPlan{planId: $planId, healthPlanName: $healthPlanName, rate: $rate}';
  }
}

class HealthPlanDetailsResponse {
  final int code;
  final List<HealthPlanDetails> healthPlanDetailsList;

  HealthPlanDetailsResponse({
    this.code = 195,
    this.healthPlanDetailsList = const [],
  });

  factory HealthPlanDetailsResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = json['HealthPlanDetails'] ?? []; // Note: Key is 'HealthPlanDetails' not 'HealthPlanDetailsList'
    print('🔍 [HealthPlanDetailsResponse] Raw list from JSON: $list');

    return HealthPlanDetailsResponse(
      code: _parseInt(json['code']) ?? 195,
      healthPlanDetailsList: list.map((item) {
        print('🔍 [HealthPlanDetailsResponse] Parsing item: $item');
        return HealthPlanDetails.fromJson(item);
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

class HealthPlanDetails {
  final int planId;
  final String serviceName;

  HealthPlanDetails({
    this.planId = -1,
    this.serviceName = "",
  });

  factory HealthPlanDetails.fromJson(Map<String, dynamic> json) {
    return HealthPlanDetails(
      planId: _parseInt(json['PlanId']) ?? -1,
      serviceName: json['ServiceName'] as String? ?? "",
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
    return 'HealthPlanDetails{planId: $planId, serviceName: $serviceName}';
  }
}