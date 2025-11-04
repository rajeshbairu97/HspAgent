import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../../models/booking_data.dart';
import '../../../providers/booking_provider.dart';
import 'package:dio/dio.dart';

class SelectDepartmentStep extends StatefulWidget {
  const SelectDepartmentStep({super.key});

  @override
  State<SelectDepartmentStep> createState() => _SelectDepartmentStepState();
}

class _SelectDepartmentStepState extends State<SelectDepartmentStep> {
  List<Department> departmentList = [];
  int? selectedIndex;
  bool isLoading = true;
  bool isEmpty = false;


  @override
  void initState() {
    super.initState();
    _fetchDepartments();
  }


  Future<void> _fetchDepartments() async {
    setState(() {
      isLoading = true;
      isEmpty = false;
    });

    try {
      final dio = Dio();
      final response = await dio.get(
        'http://saycure.bluefoxsystems.biz/tchAPI/getDepartmentList.php',
      );

      debugPrint('Raw API Response: ${response.data}');

      // Parse JSON safely (handles BOM or leading whitespace)
      final responseData = response.data is String
          ? jsonDecode(
        (response.data as String).trimLeft().replaceFirst(RegExp(r'^\uFEFF'), ''),
      )
          : response.data;

      final code = responseData['code'] ?? 195;

      if (code == 200) {
        final departmentsJson = responseData['DepartmentsList'] as List<dynamic>;
        departmentList = departmentsJson.map((json) => Department.fromJson(json)).toList();

        if (departmentList.isEmpty) {
          isEmpty = true;
        }
      } else {
        isEmpty = true;
      }
    } catch (e) {
      isEmpty = true;
      debugPrint('Error fetching departments: $e');
    }

    setState(() {
      isLoading = false;
    });
  }


  void _onDepartmentSelected(int index) {
    setState(() {
      selectedIndex = index;
      BookingData.selectedDepartment = departmentList[index];
    });

    // Move to next step
    Provider.of<BookingProvider>(context, listen: false).nextStep();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.medical_services, size: 120, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "Sorry! No Departments Available",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      itemCount: departmentList.length,
      itemBuilder: (context, index) {
        final department = departmentList[index];

        return Card(
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
          child: ListTile(
            leading: const Icon(Icons.health_and_safety, size: 36, color: Colors.teal),
            title: Text(
              department.DepartmentName,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            trailing: TextButton(
              onPressed: () => _onDepartmentSelected(index),
              style: TextButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              child: const Text("Select"),
            ),
          ),
        );
      },
    );
  }
}


class Department {
  int DepartmentId;
  String DepartmentName;
  bool isSelected;

  Department({
    this.DepartmentId = -1,
    this.DepartmentName = '',
    this.isSelected = false,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      DepartmentId: int.tryParse(json['DepartmentId'].toString()) ?? -1,
      DepartmentName: json['DepartmentName'] ?? '',
      isSelected: json['IsSelected'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'DepartmentId': DepartmentId,
    'DepartmentName': DepartmentName,
    'IsSelected': isSelected,
  };
}

