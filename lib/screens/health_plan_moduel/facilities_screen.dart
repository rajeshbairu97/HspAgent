import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';

class FacilitiesScreen extends StatefulWidget {
  const FacilitiesScreen({super.key});

  @override
  State<FacilitiesScreen> createState() => _FacilitiesScreenState();
}

class _FacilitiesScreenState extends State<FacilitiesScreen> {
  final List<Facilities> _facilitiesList = [];
  bool _isLoading = true;
  int _apiRetryCount = 0;

  @override
  void initState() {
    super.initState();
    _setStatusBarColor();
    _getFacilities();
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
                  : _facilitiesList.isEmpty
                  ? _buildEmptyState()
                  : _buildFacilitiesList(),
            ),
          ],
        ),
      ),
    );
  }

  // App Bar Widget
  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Facilities',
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
        "No Facilities Found",
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey,
        ),
      ),
    );
  }

  // Facilities List
  Widget _buildFacilitiesList() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: _facilitiesList.length,
      itemBuilder: (context, index) {
        return FacilityCard(facility: _facilitiesList[index]);
      },
    );
  }

  // API Call to Get Facilities
  Future<void> _getFacilities() async {
    print('🔹 [Facilities] Getting facilities list');

    try {
      setState(() {
        _isLoading = true;
      });

      final response = await http.get(
        Uri.parse('http://saycure.bluefoxsystems.biz/tchAPI/getFacillities.php'),
      );

      print('✅ [Facilities] Facilities API completed. Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Handle BOM/UTF-8 issues
        String responseBody = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        print('🔍 [Facilities] Raw response: $responseBody');

        try {
          final Map<String, dynamic> data = json.decode(responseBody);
          final facilitiesResponse = FacilitiesResponse.fromJson(data);

          print('📊 [Facilities] Response code: ${facilitiesResponse.code}');
          print('📊 [Facilities] Facilities count: ${facilitiesResponse.facilitiesList.length}');

          if (facilitiesResponse.code == 200) {
            if (facilitiesResponse.facilitiesList.isNotEmpty) {
              setState(() {
                _facilitiesList.clear();
                _facilitiesList.addAll(facilitiesResponse.facilitiesList);
                _isLoading = false;
              });
              print('✅ [Facilities] Successfully loaded ${_facilitiesList.length} facilities');
            } else {
              print('ℹ️ [Facilities] No facilities found');
              setState(() {
                _isLoading = false;
              });
              _showSnackBar('No Facilities Found');
            }
          } else if (facilitiesResponse.code == 195) {
            _retryGetFacilities();
          } else {
            setState(() {
              _isLoading = false;
            });
            _showSnackBar('Unexpected response from server');
          }
        } catch (e) {
          print('❌ [Facilities] Error parsing facilities JSON: $e');
          setState(() {
            _isLoading = false;
          });
          _showSnackBar('Error parsing facilities data');
        }
      } else {
        print('❌ [Facilities] API error: ${response.statusCode}');
        setState(() {
          _isLoading = false;
        });
        _showSnackBar('Network error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [Facilities] Error getting facilities: $e');
      _showSnackBar('Error loading facilities');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Retry Logic
  void _retryGetFacilities() {
    if (_apiRetryCount < 3) {
      _apiRetryCount++;
      print('🔄 [Facilities] Retrying facilities API ($_apiRetryCount/3)');
      _getFacilities();
    } else {
      print('❌ [Facilities] Max retries reached for facilities');
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Server is taking longer than expected');
    }
  }

  // Snackbar Utility
  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

// Facility Card Widget
class FacilityCard extends StatelessWidget {
  final Facilities facility;

  const FacilityCard({
    super.key,
    required this.facility,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Facility Icon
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
            const SizedBox(height: 8),
            // Facility Name
            Text(
              facility.facilityName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// Data Models
class FacilitiesResponse {
  final int code;
  final List<Facilities> facilitiesList;

  FacilitiesResponse({
    this.code = 195,
    this.facilitiesList = const [],
  });

  factory FacilitiesResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = json['FacilitiesList'] ?? [];
    print('🔍 [FacilitiesResponse] Raw list from JSON: $list');

    return FacilitiesResponse(
      code: _parseInt(json['code']) ?? 195,
      facilitiesList: list.map((item) {
        print('🔍 [FacilitiesResponse] Parsing item: $item');
        return Facilities.fromJson(item);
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

class Facilities {
  final String facilitiyId;
  final String facilityName;

  Facilities({
    this.facilitiyId = "",
    this.facilityName = "",
  });

  factory Facilities.fromJson(Map<String, dynamic> json) {
    return Facilities(
      facilitiyId: json['FacilitiyId'] as String? ?? "",
      facilityName: json['FacilityName'] as String? ?? "",
    );
  }

  @override
  String toString() {
    return 'Facilities{facilitiyId: $facilitiyId, facilityName: $facilityName}';
  }
}