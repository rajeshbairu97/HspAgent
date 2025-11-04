import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:ftpconnect/ftpconnect.dart';

class ServiceRequestScreen extends StatefulWidget {
  const ServiceRequestScreen({Key? key}) : super(key: key);

  @override
  State<ServiceRequestScreen> createState() => _ServiceRequestScreenState();
}

class _ServiceRequestScreenState extends State<ServiceRequestScreen> {
  final TextEditingController _regNoController = TextEditingController();
  final TextEditingController _mobileNoController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _selectedTab = 1; // 1: Lab, 2: Pharmacy
  int _selectedGender = 0; // 0: Not selected, 1: Male, 2: Female, 3: Other
  bool _isLoading = false;
  bool _imageSelected = false;
  File? _selectedImage;
  String _imagePath = '';

  List<Patient> _patientList = [];

  // API Base URL
  static const String _baseUrl = 'http://saycure.bluefoxsystems.biz/tchAPI/';

  @override
  void initState() {
    super.initState();
    _getPatientDetails();
    _setupTextListeners();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Service Request',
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

  Color _getBackgroundColor() {
    return _selectedTab == 1
        ? const Color(0xFFf0f8ff) // Lab background color
        : const Color(0xFFfff0f5); // Pharmacy background color
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Tab Selection
          _buildTabSelection(),

          // Form Content
          _buildFormContent(),
        ],
      ),
    );
  }

  Widget _buildTabSelection() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _selectLabTab(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedTab == 1 ? const Color(0xFF009869) : Colors.transparent,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(8),
                  ),
                ),
                child: Text(
                  'Lab',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    color: _selectedTab == 1 ? Colors.white : Colors.black,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _selectPharmacyTab(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _selectedTab == 2 ? const Color(0xFF009869) : Colors.transparent,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(8),
                  ),
                ),
                child: Text(
                  'Pharmacy',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    color: _selectedTab == 2 ? Colors.white : Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormContent() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Registration No
            _buildTextFieldWithTitle(
              title: 'RegistrationNo',
              controller: _regNoController,
              hintText: 'Search RegNo...',
            ),

            const SizedBox(height: 12),

            // Mobile No
            _buildTextFieldWithTitle(
              title: 'MobileNo',
              controller: _mobileNoController,
              hintText: 'MobileNo',
              keyboardType: TextInputType.phone,
              maxLength: 10,
            ),

            const SizedBox(height: 12),

            // Name and Age Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _buildTextFieldWithTitle(
                    title: 'Patient Name',
                    controller: _nameController,
                    hintText: 'Name',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Age',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Age',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Address
            _buildTextFieldWithTitle(
              title: 'Address',
              controller: _addressController,
              hintText: 'Enter Address',
            ),

            const SizedBox(height: 12),

            // Street
            _buildTextFieldWithTitle(
              title: 'Street',
              controller: _streetController,
              hintText: 'Enter Street',
            ),

            const SizedBox(height: 12),

            // Gender
            _buildGenderSelection(),

            const SizedBox(height: 12),

            // Description
            _buildTextFieldWithTitle(
              title: 'Description',
              controller: _descriptionController,
              hintText: 'Enter description',
              maxLines: 4,
            ),

            const SizedBox(height: 20),

            // Add Photo Button
            _buildAddPhotoButton(),

            const SizedBox(height: 12),

            // Selected Image Preview
            if (_imageSelected && _selectedImage != null) _buildImagePreview(),

            const SizedBox(height: 24),

            // Save Button
            _buildSaveButton(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFieldWithTitle({
    required String title,
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gender',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: RadioListTile<int>(
                title: const Text('Male'),
                value: 1,
                groupValue: _selectedGender,
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
              ),
            ),
            Expanded(
              child: RadioListTile<int>(
                title: const Text('Female'),
                value: 2,
                groupValue: _selectedGender,
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
              ),
            ),
            Expanded(
              child: RadioListTile<int>(
                title: const Text('Other'),
                value: 3,
                groupValue: _selectedGender,
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddPhotoButton() {
    return GestureDetector(
      onTap: _requestStoragePermission,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.camera_alt, size: 24, color: Colors.black),
            SizedBox(width: 8),
            Text(
              'Add Photos',
              style: TextStyle(
                fontSize: 18,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Center(
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black),
        ),
        child: Image.file(
          _selectedImage!,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Center(
      child: _isLoading
          ? Container(
        width: 200,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF009869),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      )
          : SizedBox(
        width: 200,
        child: ElevatedButton(
          onPressed: _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF009869),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Save',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  void _selectLabTab() {
    setState(() {
      _selectedTab = 1;
    });
  }

  void _selectPharmacyTab() {
    setState(() {
      _selectedTab = 2;
    });
  }

  void _setupTextListeners() {
    _regNoController.addListener(() {
      if (_regNoController.text.isNotEmpty) {
        _filterListByRegNo(_regNoController.text);
      }
    });

    _mobileNoController.addListener(() {
      if (_mobileNoController.text.length == 10) {
        _filterListByMobileNo(_mobileNoController.text);
      } else {
        _clearSearchByMobileNo();
      }
    });
  }

  void _filterListByRegNo(String filterText) {
    final filteredList = _patientList.where((patient) =>
        patient.regNo.toLowerCase().contains(filterText.toLowerCase())).toList();

    if (filteredList.isNotEmpty) {
      final patient = filteredList.first;
      _fillPatientDetails(patient);
    } else {
      _clearPatientDetails();
    }
  }

  void _filterListByMobileNo(String filterText) {
    final filteredList = _patientList.where((patient) =>
    patient.phone == filterText).toList();

    if (filteredList.isNotEmpty) {
      if (filteredList.length == 1) {
        _fillPatientDetails(filteredList.first);
      } else {
        // Show dialog for multiple patients (simplified version)
        _showPatientSelectionDialog(filteredList);
      }
    }
  }

  void _showPatientSelectionDialog(List<Patient> patients) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Patient'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: patients.length,
            itemBuilder: (context, index) {
              final patient = patients[index];
              return ListTile(
                title: Text('${patient.patientName} (${patient.regNo})'),
                onTap: () {
                  _fillPatientDetails(patient);
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _fillPatientDetails(Patient patient) {
    setState(() {
      _regNoController.text = patient.regNo;
      _mobileNoController.text = patient.phone;
      _nameController.text = patient.patientName;
      _ageController.text = _calculateAge(patient.dob.date);
      _addressController.text = patient.address;
      _streetController.text = patient.street;
      _selectedGender = patient.gender;
    });
  }

  void _clearPatientDetails() {
    setState(() {
      _mobileNoController.clear();
      _nameController.clear();
      _ageController.clear();
      _addressController.clear();
      _streetController.clear();
      _selectedGender = 0;
    });
  }

  void _clearSearchByMobileNo() {
    _clearPatientDetails();
  }

  String _calculateAge(String dateString) {
    try {
      // Parse the date string (assuming format: "yyyy-MM-dd HH:mm:ss.SSSSSS")
      final parts = dateString.split(' ')[0].split('-');
      if (parts.length >= 3) {
        final birthYear = int.parse(parts[0]);
        final currentYear = DateTime.now().year;
        final age = currentYear - birthYear;
        return age.toString();
      }
    } catch (e) {
      print('❌ [ServiceRequest] Error calculating age: $e');
    }
    return '';
  }

  Future<void> _getPatientDetails() async {
    print('🔹 [ServiceRequest] Fetching patient details');

    try {
      final prefs = await SharedPreferences.getInstance();
      final userMobileNo = prefs.getString('mobileNumber') ?? '';

      final response = await http.post(
        Uri.parse('${_baseUrl}getPatientDetails.php'),
        body: {
          'MobileNumber': userMobileNo,
        },
      );

      final cleanedResponse = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
      final jsonResponse = json.decode(cleanedResponse);
      final patientResponse = GetPatientsDetailsListResponse.fromJson(jsonResponse);

      if (patientResponse.code == 200) {
        print('✅ [ServiceRequest] Patient details list ${patientResponse.patientDetailsList.length}');

        print('✅ [ServiceRequest] Patient details loaded successfully');
        setState(() {
          _patientList = patientResponse.patientDetailsList;
        });

        // Auto-fill if user has reg no
        final userRegNo = prefs.getString('regNo') ?? '0';
        if (userRegNo != '0') {
          _filterListByRegNo(userRegNo);
        }
      } else {
        print('❌ [ServiceRequest] Failed to load patient details');
      }
    } catch (e) {
      print('❌ [ServiceRequest] Error fetching patient details: $e');
    }
  }

  Future<void> _submitForm() async {
    print('🔹 [ServiceRequest] Submitting service request');

    if (!_validateForm()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final labDetailsData = LabDetailsData(
        orderNo: '1',
        regNo: _regNoController.text.trim(),
        patientName: _nameController.text.trim(),
        address: _addressController.text.trim(),
        street: _streetController.text.trim(),
        mobileNumber: _mobileNoController.text.trim(),
        prescription: _descriptionController.text.trim(),
        inputType: _selectedTab.toString(),
        prescriptionImage: '0',
      );

      if (_imageSelected && _selectedImage != null) {
        print('🔹 [ServiceRequest] Uploading image first');
        await _uploadImageAndSubmit(labDetailsData);
      } else {
        print('🔹 [ServiceRequest] Submitting without image');
        await _postLabDetails(labDetailsData);
      }
    } catch (e) {
      print('❌ [ServiceRequest] Error submitting form: $e');
      _showSnackBar('Failed to submit request');
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool _validateForm() {
    if (_nameController.text.isEmpty) {
      _showSnackBar('Patient Name is required');
      return false;
    }

    if (_mobileNoController.text.length != 10) {
      _showSnackBar('Enter valid 10-digit mobile number');
      return false;
    }

    if (_ageController.text.isEmpty) {
      _showSnackBar('Age is required');
      return false;
    }

    if (_addressController.text.isEmpty) {
      _showSnackBar('Address is required');
      return false;
    }

    if (_streetController.text.isEmpty) {
      _showSnackBar('Street is required');
      return false;
    }

    if (_selectedGender == 0) {
      _showSnackBar('Please select gender');
      return false;
    }

    if (_descriptionController.text.isEmpty) {
      _showSnackBar('Description is required');
      return false;
    }

    return true;
  }

  Future<void> _uploadImageAndSubmit(LabDetailsData labDetailsData) async {
    try {
      final remoteDirectory = _selectedTab == 1
          ? 'LabPrescriptionImages/'
          : 'PharmacyPrescriptionImages/';

      final fileName = await _getImageName();
      final uploadSuccess = await _uploadImageToFTP(remoteDirectory, _imagePath, fileName);

      if (uploadSuccess) {
        print('✅ [ServiceRequest] Image uploaded successfully');
        labDetailsData.prescriptionImage = fileName;
        await _postLabDetails(labDetailsData);
      } else {
        print('❌ [ServiceRequest] Failed to upload image');
        _showSnackBar('Failed to upload image');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ [ServiceRequest] Error in image upload: $e');
      _showSnackBar('Failed to upload image');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _postLabDetails(LabDetailsData labDetailsData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('userId') ?? '';

      labDetailsData.userId = userId;

      final response = await http.post(
        Uri.parse('${_baseUrl}InsertLabOrderDetails.php'),
        body: labDetailsData.toJson(),
      );

      final cleanedResponse = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');
      final jsonResponse = json.decode(cleanedResponse);
      final labOrderResponse = LabOrderResponse.fromJson(jsonResponse);

      if (labOrderResponse.code == 200) {
        print('✅ [ServiceRequest] Request submitted successfully');
        _showSnackBar('Request Submitted Successfully');
        Navigator.of(context).pop();
      } else {
        print('❌ [ServiceRequest] Failed to submit request');
        _showSnackBar('Failed to submit request');
      }
    } catch (e) {
      print('❌ [ServiceRequest] Error posting lab details: $e');
      _showSnackBar('Failed to submit request');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _requestStoragePermission() async {
    print('🔹 [ServiceRequest] Requesting storage permission');

    final status = await Permission.photos.request();

    if (status.isGranted) {
      _openGallery();
    } else {
      _showSnackBar('Storage permission denied');
    }
  }

  Future<void> _openGallery() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        final fileSize = await file.length();

        // Check file size (2MB limit)
        if (fileSize > 2 * 1024 * 1024) {
          _showSnackBar('Image size exceeds 2MB');
          return;
        }

        setState(() {
          _selectedImage = file;
          _imagePath = pickedFile.path;
          _imageSelected = true;
        });

        print('✅ [ServiceRequest] Image selected: ${pickedFile.path}');
      }
    } catch (e) {
      print('❌ [ServiceRequest] Error picking image: $e');
      _showSnackBar('Error selecting image');
    }
  }

  Future<String> _getImageName() async {
    final prefs = await SharedPreferences.getInstance();
    final userMobileNo = prefs.getString('userMobileNo') ?? '';
    final now = DateTime.now();
    final formattedDate = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';

    return '${userMobileNo}_$formattedDate';
  }

  Future<bool> _uploadImageToFTP(String remoteDirectory, String localFilePath, String fileName) async {
    try {
      print('🔹 [ServiceRequest] Starting FTP upload to: $remoteDirectory');

      // Create FTP connection
      final ftp = FTPConnect(
        'saycure.bluefoxsystems.biz',
        user: 'bfstch',
        pass: 'tchftp@2023',
        port: 21,
      );

      // Connect to FTP server
      await ftp.connect();
      print('✅ [ServiceRequest] Connected to FTP server');

      // Change to remote directory
      await ftp.changeDirectory(remoteDirectory);
      print('✅ [ServiceRequest] Changed to directory: $remoteDirectory');

      // Get file extension
      final originalFileName = File(localFilePath).path.split('/').last;
      final fileExtension = originalFileName.contains('.')
          ? originalFileName.substring(originalFileName.lastIndexOf('.'))
          : '.jpg';

      final remoteFileName = '$fileName$fileExtension';

      // Upload file - CORRECT METHOD CALL
      final file = File(localFilePath);
      await ftp.uploadFile(
        file,
        sRemoteName: remoteFileName,
      );

      // Disconnect
      await ftp.disconnect();

      print('✅ [ServiceRequest] FTP upload successful: $remoteFileName');
      return true;

    } catch (e) {
      print('❌ [ServiceRequest] FTP upload error: $e');
      return false;
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: message.contains('Success') ? const Color(0xFF009869) : Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _regNoController.dispose();
    _mobileNoController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _addressController.dispose();
    _streetController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

// Data Models (same as before)
class GetPatientsDetailsListResponse {
  final int code;
  final List<Patient> patientDetailsList;

  GetPatientsDetailsListResponse({
    required this.code,
    required this.patientDetailsList,
  });

  factory GetPatientsDetailsListResponse.fromJson(Map<String, dynamic> json) {
    return GetPatientsDetailsListResponse(
      code: _parseInt(json['code']),
      patientDetailsList: (json['PatientDetaislList'] as List? ?? [])
          .map((item) => Patient.fromJson(item))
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

class Patient {
  final String patientId;
  final String regNo;
  final String patientName;
  final int gender;
  final String phone;
  final String address;
  final String street;
  final ShiftTime dob;

  Patient({
    required this.patientId,
    required this.regNo,
    required this.patientName,
    required this.gender,
    required this.phone,
    required this.address,
    required this.street,
    required this.dob,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      patientId: _parseString(json['PatientId']),
      regNo: _parseString(json['RegNo']),
      patientName: _parseString(json['PatientName']),
      gender: _parseInt(json['Gender']),
      phone: _parseString(json['Phone']),
      address: _parseString(json['Address']),
      street: _parseString(json['Street']),
      dob: ShiftTime.fromJson(json['DOB']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return -1;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? -1;
    return -1;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}

class LabDetailsData {
  String orderNo;
  String regNo;
  String patientName;
  String address;
  String street;
  String mobileNumber;
  String prescription;
  String userId;
  String inputType;
  String prescriptionImage;

  LabDetailsData({
    required this.orderNo,
    required this.regNo,
    required this.patientName,
    required this.address,
    required this.street,
    required this.mobileNumber,
    required this.prescription,
    required this.inputType,
    required this.prescriptionImage,
    this.userId = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'OrderNo': orderNo,
      'RegNo': regNo,
      'PatientName': patientName,
      'Address': address,
      'Street': street,
      'MobileNumber': mobileNumber,
      'Prescription': prescription,
      'UserID': userId,
      'InputType': inputType,
      'PrescriptionImage': prescriptionImage,
    };
  }
}

class LabOrderResponse {
  final int code;
  final String message;

  LabOrderResponse({
    required this.code,
    required this.message,
  });

  factory LabOrderResponse.fromJson(Map<String, dynamic> json) {
    return LabOrderResponse(
      code: _parseInt(json['code']),
      message: _parseString(json['message']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 195;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 195;
    return 195;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}

class ShiftTime {
  final String date;
  final int timezoneType;
  final String timezone;

  ShiftTime({
    required this.date,
    required this.timezoneType,
    required this.timezone,
  });

  factory ShiftTime.fromJson(Map<String, dynamic> json) {
    return ShiftTime(
      date: _parseString(json['date']),
      timezoneType: _parseInt(json['timezone_type']),
      timezone: _parseString(json['timezone']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return -1;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? -1;
    return -1;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}