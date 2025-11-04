import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _regNoController = TextEditingController(text: 'H');
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _houseController = TextEditingController();

  int _selectedGender = 0; // 1 = Male, 2 = Female
  bool _isLoading = false;
  bool _isTCAccepted = false;
  int _apiRetryCount = 0;

  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://saycure.bluefoxsystems.biz/tchAPI/',
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ));


  @override
  void initState() {
    super.initState();
    _nameController.addListener(_capitalizeName);
    _regNoController.addListener(_formatRegNo);
  }

  void _capitalizeName() {
    final text = _nameController.text;
    final capitalized = text.split(' ').map((e) {
      if (e.isEmpty) return '';
      return e[0].toUpperCase() + e.substring(1).toLowerCase();
    }).join(' ');

    if (capitalized != text) {
      _nameController.value = _nameController.value.copyWith(
        text: capitalized,
        selection: TextSelection.collapsed(offset: capitalized.length),
      );
    }
  }

  void _formatRegNo() {
    String text = _regNoController.text.toUpperCase();
    if (!text.startsWith('H')) text = 'H';
    if (text.length > 3 && !text.contains('-')) text = text.substring(0, 3) + '-' + text.substring(3);
    _regNoController.value = _regNoController.value.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _submitRegistration() {
    final regNo = _regNoController.text.trim();
    final name = _nameController.text.trim();
    final mobile = _mobileController.text.trim();
    final age = _ageController.text.trim();
    final place = _placeController.text.trim();
    final house = _houseController.text.trim();

    // Validations
    if (name.isEmpty) return _showToast('Missing Name');
    if (mobile.length != 10) return _showToast('Enter Valid Mobile Number');
    if (age.isEmpty) return _showToast('Missing Age');
    if (place.isEmpty) return _showToast('Missing Place');
    if (house.isEmpty) return _showToast('Missing House Name');
    if (_selectedGender == 0) return _showToast('Select Gender');
    if (!_isTCAccepted) return _showToast('Accept Terms and Conditions');

    final data = {
      "RegNo": regNo.length <= 4 ? '0' : regNo,
      "Username": name.toUpperCase(),
      "MobileNumber": mobile,
      "Age": int.parse(age),
      "Place": place.toUpperCase(),
      "HouseName": house.toUpperCase(),
      "Gender": _selectedGender,
    };

    _callRegisterAPI(data);
  }

  Future<void> _callRegisterAPI(Map<String, dynamic> data) async {
    setState(() => _isLoading = true);

    try {
      final response = await _dio.post(
        'saycureRegister.php',
        data: FormData.fromMap(data),
      );

      debugPrint('Raw API Response: ${response.data}');

      // Parse JSON safely
      final responseData = response.data is String
          ? jsonDecode((response.data as String).trimLeft().replaceFirst(RegExp(r'^\uFEFF'), ''))
          : response.data;

      final code = responseData['code'];
      final message = responseData['message'] ?? '';

      switch (code) {
        case 200:
          _showToast('User Registered Successfully \n Please Login');
          Navigator.pop(context); // go back to login
          break;
        case 198:
          _showToast(message);
          break;
        case 195:
          _retryAPICall();
          break;
        default:
          _showToast('Something went wrong');
      }
    } on DioException catch (e, stackTrace) {
      debugPrint('DioException: ${e.message}');
      debugPrint('DioException StackTrace: $stackTrace');
      _showToast('API Error occurred, check logs');
    } catch (e, stackTrace) {
      debugPrint('Unexpected Error: $e');
      debugPrint('StackTrace: $stackTrace');
      _showToast('Unexpected Error occurred, check logs');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _retryAPICall() {
    if (_apiRetryCount < 3) {
      _apiRetryCount++;
      _showToast('Retrying... ($_apiRetryCount)');
      _submitRegistration();
    } else {
      _showToast('Server is taking longer time');
      _apiRetryCount = 0;
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _regNoController, decoration: const InputDecoration(labelText: 'RegNo')),
            const SizedBox(height: 8),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'User Name')),
            const SizedBox(height: 8),
            TextField(controller: _mobileController, decoration: const InputDecoration(labelText: 'Mobile Number'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: _ageController, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: _houseController, decoration: const InputDecoration(labelText: 'House Name')),
            const SizedBox(height: 8),
            TextField(controller: _placeController, decoration: const InputDecoration(labelText: 'Place')),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: RadioListTile<int>(
                    value: 1,
                    groupValue: _selectedGender,
                    title: const Text('Male'),
                    onChanged: (val) => setState(() => _selectedGender = val!),
                  ),
                ),
                Expanded(
                  child: RadioListTile<int>(
                    value: 2,
                    groupValue: _selectedGender,
                    title: const Text('Female'),
                    onChanged: (val) => setState(() => _selectedGender = val!),
                  ),
                ),
              ],
            ),

            Row(
              children: [
                Checkbox(value: _isTCAccepted, onChanged: (val) => setState(() => _isTCAccepted = val!)),
                const Text('I agree to Terms and Conditions'),
              ],
            ),

            const SizedBox(height: 16),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _submitRegistration,
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}
