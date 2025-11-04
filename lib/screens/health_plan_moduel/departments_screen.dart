import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../models/doctor.dart';
import '../appointment/steps/select_department_step.dart';

// Global state for departments and doctors
class DepartmentList {
  static List<Department> departmentList = [];
  static Department? selectedDepartment;
}

class DoctorsList {
  static List<Doctor> doctorList = [];
}

class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  final List<Department> _departmentList = [];
  bool _isLoading = true;
  int _apiRetryCount = 0;

  @override
  void initState() {
    super.initState();
    _setStatusBarColor();
    _callAPIAndObserve();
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
                  : _departmentList.isEmpty
                  ? _buildEmptyState()
                  : _buildDepartmentList(),
            ),
          ],
        ),
      ),
    );
  }



  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Departments',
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/medicine.png',
            width: 160,
            height: 160,
          ),
          const SizedBox(height: 16),
          const Text(
            "Sorry! No Departments Available",
            style: TextStyle(
              fontSize: 20,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Department List
  Widget _buildDepartmentList() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemCount: _departmentList.length,
      itemBuilder: (context, index) {
        return DepartmentCard(
          department: _departmentList[index],
          onTap: () => _onDepartmentSelected(_departmentList[index]),
        );
      },
    );
  }

  // Department Selection Handler
  void _onDepartmentSelected(Department department) async {
    print('🔹 [Departments] Department selected: ${department.DepartmentName}');
    DepartmentList.selectedDepartment = department;

    // Get doctors for the selected department
    final doctors = await _getDoctorsByDepartment(department.DepartmentId);

    if (doctors.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ShowDoctorsScreen(doctors: doctors),
        ),
      );
    } else {
      _showSnackBar('No doctors available for ${department.DepartmentName}');
    }
  }

  // Get doctors by department
  Future<List<Doctor>> _getDoctorsByDepartment(int departmentId) async {
    print('🔹 [Departments] Getting doctors for department: $departmentId');

    try {
      final doctors = await DoctorApi().getDoctorsByDate(_getCurrentDate());
      print('✅ [Departments] Found ${doctors.length} total doctors');

      // Filter doctors by department
      final filteredDoctors = doctors.where((doctor) => int.tryParse(doctor.department) == departmentId).toList();
      print('✅ [Departments] Filtered to ${filteredDoctors.length} doctors for department $departmentId');

      return filteredDoctors;
    } catch (e) {
      print('❌ [Departments] Error getting doctors: $e');
      return [];
    }
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  // API Logic
  void _callAPIAndObserve() {
    if (DepartmentList.departmentList.isEmpty) {
      _getDepartmentList();
      print('🔹 [Departments] GET Departments API Called');
    } else {
      _initDepartmentList();
    }
  }

  void _initDepartmentList() {
    setState(() {
      _departmentList.clear();
      _departmentList.addAll(DepartmentList.departmentList);
      _isLoading = false;
    });
  }

  Future<void> _getDepartmentList() async {
    print('🔹 [Departments] Getting department list');

    try {
      setState(() {
        _isLoading = true;
      });

      final response = await http.get(
        Uri.parse('http://saycure.bluefoxsystems.biz/tchAPI/getDepartmentList.php'),
      );

      print('✅ [Departments] Department API completed. Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        // Handle BOM/UTF-8 issues
        String responseBody = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        print('🔍 [Departments] Raw response: $responseBody');

        try {
          final Map<String, dynamic> data = json.decode(responseBody);
          final departmentResponse = DepartmentResponse.fromJson(data);

          print('📊 [Departments] Response code: ${departmentResponse.code}');
          print('📊 [Departments] Departments count: ${departmentResponse.departmentsList.length}');

          if (departmentResponse.code == 200) {
            // Update global state
            DepartmentList.departmentList = departmentResponse.departmentsList;

            if (departmentResponse.departmentsList.isNotEmpty) {
              _initDepartmentList();
            } else {
              setState(() {
                _isLoading = false;
              });
              _showSnackBar('No Departments Found');
            }
          } else if (departmentResponse.code == 195) {
            _retryGetDepartmentList();
          } else {
            setState(() {
              _isLoading = false;
            });
            _showSnackBar('Unexpected response from server');
          }
        } catch (e) {
          print('❌ [Departments] Error parsing department JSON: $e');
          setState(() {
            _isLoading = false;
          });
          _showSnackBar('Error parsing department data');
        }
      } else {
        print('❌ [Departments] API error: ${response.statusCode}');
        setState(() {
          _isLoading = false;
        });
        _showSnackBar('Network error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ [Departments] Error getting department list: $e');
      _showSnackBar('Error loading departments');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Retry Logic
  void _retryGetDepartmentList() {
    if (_apiRetryCount < 3) {
      _apiRetryCount++;
      print('🔄 [Departments] Retrying department API ($_apiRetryCount/3)');
      _getDepartmentList();
    } else {
      print('❌ [Departments] Max retries reached for departments');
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

// Updated ShowDoctorsScreen to accept doctors as parameter
class ShowDoctorsScreen extends StatefulWidget {
  final List<Doctor> doctors;

  const ShowDoctorsScreen({
    super.key,
    required this.doctors,
  });

  @override
  State<ShowDoctorsScreen> createState() => _ShowDoctorsScreenState();
}

class _ShowDoctorsScreenState extends State<ShowDoctorsScreen> {
  @override
  void initState() {
    super.initState();
    _setStatusBarColor();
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
              child: widget.doctors.isEmpty
                  ? _buildEmptyState()
                  : _buildDoctorsList(),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Departments',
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


  // Empty State
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/medicine.png',
            width: 160,
            height: 160,
          ),
          const SizedBox(height: 16),
          const Text(
            "Sorry! No Doctors Available",
            style: TextStyle(
              fontSize: 20,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Doctors List
  Widget _buildDoctorsList() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: widget.doctors.length,
      itemBuilder: (context, index) {
        return DoctorCard(doctor: widget.doctors[index]);
      },
    );
  }
}

// DoctorApi class (add this)
class DoctorApi {
  final Dio _dio = Dio(
    BaseOptions(baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/'),
  );

  Future<List<Doctor>> getDoctorsByDate(String date) async {
    print('🔹 [DoctorApi] Starting API call → getDoctorsList_ByDate.php');
    print('📅 [DoctorApi] SelectedDate = $date');

    try {
      final response = await _dio.post(
        'getDoctorsList_ByDate.php',
        data: FormData.fromMap({'SelectedDate': date}),
      );

      print('✅ [DoctorApi] API call completed. Status: ${response.statusCode}');
      print('📦 [DoctorApi] Raw Response: ${response.data.toString()}');

      dynamic data = response.data;

      // Handle BOM/UTF-8 issues (sometimes PHP adds BOM bytes)
      if (data is String) {
        data = data.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
        data = jsonDecode(data);
      }

      if (data['code'] == 200) {
        final List<dynamic> list = data['DoctorsList'] ?? [];
        print('👨‍⚕️ [DoctorApi] Parsed ${list.length} doctors from API.');
        return list.map((json) => Doctor.fromJson(json)).toList();
      } else {
        print('⚠️ [DoctorApi] Unexpected API code: ${data['code']}');
        return [];
      }
    } catch (e, stack) {
      print('❌ [DoctorApi] Error fetching doctors: $e');
      print(stack);
      return [];
    }
  }
}

class DepartmentResponse {
  final int code;
  final List<Department> departmentsList;
  final List<Doctor> doctorsList;

  DepartmentResponse({
    this.code = 195,
    this.departmentsList = const [],
    this.doctorsList = const [],
  });

  factory DepartmentResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> deptList = json['DepartmentsList'] ?? [];
    final List<dynamic> docList = json['DoctorsList'] ?? [];

    print('🔍 [DepartmentResponse] Raw departments list: $deptList');
    print('🔍 [DepartmentResponse] Raw doctors list: $docList');

    return DepartmentResponse(
      code: _parseInt(json['code']) ?? 195,
      departmentsList: deptList.map((item) => Department.fromJson(item)).toList(),
      doctorsList: docList.map((item) => Doctor.fromJson(item)).toList(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}

class DepartmentCard extends StatelessWidget {
  final Department department;
  final VoidCallback onTap;

  const DepartmentCard({
    super.key,
    required this.department,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Department Icon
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
              // Department Name
              Text(
                department.DepartmentName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  final Doctor doctor;

  const DoctorCard({
    super.key,
    required this.doctor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Doctor Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.person,
                size: 24,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            // Doctor Name
            Text(
              doctor.doctorName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            // Qualification
            Text(
              doctor.qualification,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            // Registration Number
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Reg No : ",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
                Text(
                  doctor.regNo,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

