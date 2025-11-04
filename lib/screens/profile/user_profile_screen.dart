import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../api/update_profile_api.dart';
import '../../models/update_profile_response.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final TextEditingController _regNoController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileNoController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _houseNameController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();

  int _selectedGender = 0; // 0 = not selected, 1 = male, 2 = female
  bool _isLoading = false;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    print('🔹 [UserProfileScreen] Loading user data from SharedPreferences');

    try {
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        _regNoController.text = prefs.getString('regNo') ?? '';
        _nameController.text = prefs.getString('username') ?? '';
        _mobileNoController.text = prefs.getString('mobileNumber') ?? '';
        _ageController.text = prefs.getInt('age')?.toString() ?? '';
        _houseNameController.text = prefs.getString('houseName') ?? '';
        _placeController.text = prefs.getString('place') ?? '';
        _selectedGender = prefs.getInt('gender') ?? 0;
      });

      print('✅ [UserProfileScreen] User data loaded successfully');
      print('📝 [UserProfileScreen] Gender: $_selectedGender');
    } catch (e) {
      print('❌ [UserProfileScreen] Error loading user data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Stack(
          children: [
            // Main Content
            Column(
              children: [
                // App Bar

                // Content
                Expanded(
                  child: _isLoading
                      ? _buildLoadingIndicator()
                      : _buildContent(),
                ),
              ],
            ),
            // Update Progress Indicator
            if (_isUpdating) _buildUpdateProgressIndicator(),
          ],
        ),
      ),
    );
  }


  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'User Profile',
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

  // Update Progress Overlay
  Widget _buildUpdateProgressIndicator() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF009869)),
        ),
      ),
    );
  }

  // Main Content
  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          // Registration No
          _buildLabel("Registration No"),
          _buildTextField(_regNoController, "RegNo", TextInputType.text, false),

          // User Name
          _buildLabel("User Name"),
          _buildTextField(_nameController, "Name", TextInputType.text, false),

          // Mobile No and Age Row
          Row(
            children: [
              // Mobile No
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel("MobileNo"),
                    _buildTextField(_mobileNoController, "MobileNo", TextInputType.phone, false),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Age
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel("Age"),
                    _buildTextField(_ageController, "Age", TextInputType.number, false),
                  ],
                ),
              ),
            ],
          ),

          // Address
          _buildLabel("Address"),
          _buildTextField(_houseNameController, "House Name", TextInputType.text, false),
          const SizedBox(height: 6),
          _buildTextField(_placeController, "Place", TextInputType.text, true),

          // Gender
          _buildLabel("Gender"),
          _buildGenderRadioGroup(),

          // Save Button
          const SizedBox(height: 12),
          _buildSaveButton(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Label Widget
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Text Field Widget
  Widget _buildTextField(
      TextEditingController controller,
      String hint,
      TextInputType inputType,
      bool isLastField,
      ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      keyboardType: inputType,
      textInputAction: isLastField ? TextInputAction.done : TextInputAction.next,
      maxLines: 1,
    );
  }

  // Gender Radio Group
  Widget _buildGenderRadioGroup() {
    return Row(
      children: [
        Expanded(
          child: RadioListTile<int>(
            title: const Text("Male"),
            value: 1,
            groupValue: _selectedGender,
            onChanged: (value) {
              setState(() {
                _selectedGender = value!;
              });
              print('🔹 [UserProfileScreen] Gender selected: Male (1)');
            },
          ),
        ),
        Expanded(
          child: RadioListTile<int>(
            title: const Text("Female"),
            value: 2,
            groupValue: _selectedGender,
            onChanged: (value) {
              setState(() {
                _selectedGender = value!;
              });
              print('🔹 [UserProfileScreen] Gender selected: Female (2)');
            },
          ),
        ),
      ],
    );
  }

  // Save Button
  Widget _buildSaveButton() {
    return Center(
      child: ElevatedButton(
        onPressed: _onSavePressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF009869),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          minimumSize: const Size(200, 48),
        ),
        child: const Text(
          "Save",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Save Button Handler
  void _onSavePressed() {
    print('🔹 [UserProfileScreen] Save button pressed');
    _checkFields();
  }

  // Field Validation
  void _checkFields() {
    final regNo = _regNoController.text.trim();
    final patientName = _nameController.text.trim();
    final mobileNo = _mobileNoController.text.trim();
    final age = _ageController.text.trim();
    final houseName = _houseNameController.text.trim();
    final place = _placeController.text.trim();

    // Validation
    if (patientName.isEmpty) {
      _showSnackBar("Please enter your name");
      return;
    }

    if (mobileNo.length != 10) {
      _showSnackBar("Please enter a valid 10-digit mobile number");
      return;
    }

    if (age.isEmpty) {
      _showSnackBar("Please enter your age");
      return;
    }

    if (houseName.isEmpty) {
      _showSnackBar("Please enter house name");
      return;
    }

    if (place.isEmpty) {
      _showSnackBar("Please enter your place");
      return;
    }

    if (_selectedGender == 0) {
      _showSnackBar("Please select your gender");
      return;
    }

    // Create update profile object
    final updateProfile = UpdateProfile(
      regNo: regNo,
      patientName: patientName,
      mobileNumber: mobileNo,
      age: int.tryParse(age) ?? 0,
      houseName: houseName,
      place: place,
      gender: _selectedGender,
    );

    // Call API to update profile
    _updateProfileDetails(updateProfile);
  }

  // API Call to Update Profile
  Future<void> _updateProfileDetails(UpdateProfile updateProfile) async {
    print('🔹 [UserProfileScreen] Updating profile details...');

    try {
      setState(() {
        _isUpdating = true;
      });

      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('userId') ?? -1;

      if (userId == -1) {
        _showSnackBar("User not logged in");
        return;
      }

      // Use the API service class
      final userProfileApi = UserProfileApi();
      final updateResponse = await userProfileApi.updateProfileDetails(updateProfile, userId);

      print('📊 [UserProfileScreen] Update response code: ${updateResponse.code}');
      print('📊 [UserProfileScreen] Update response message: ${updateResponse.message}');

      if (updateResponse.code == 200) {
        // Update local storage with new data
        await _updateLocalUserData(updateResponse);
        _showSnackBar(updateResponse.message);
        Navigator.pop(context); // Go back to profile screen
      } else if (updateResponse.code == 195) {
        _showSnackBar("Server error, please try again");
      } else {
        _showSnackBar(updateResponse.message);
      }
    } catch (e) {
      print('❌ [UserProfileScreen] Error updating profile: $e');
      _showSnackBar("Error updating profile: $e");
    } finally {
      setState(() {
        _isUpdating = false;
      });
    }
  }
  // Update Local User Data
  Future<void> _updateLocalUserData(UpdateProfileResponse response) async {
    print('🔹 [UserProfileScreen] Updating local user data');

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('regNo', response.regNo);
      await prefs.setString('username', response.patientName);
      await prefs.setString('mobileNumber', response.mobileNumber);
      await prefs.setString('houseName', response.houseName);
      await prefs.setString('place', response.place);
      await prefs.setInt('gender', response.gender);
      await prefs.setInt('age', response.age);

      print('✅ [UserProfileScreen] Local user data updated successfully');
    } catch (e) {
      print('❌ [UserProfileScreen] Error updating local user data: $e');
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
