import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EnquiryScreen extends StatefulWidget {
  const EnquiryScreen({Key? key}) : super(key: key);

  @override
  State<EnquiryScreen> createState() => _EnquiryScreenState();
}

class _EnquiryScreenState extends State<EnquiryScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _contactNumberController = TextEditingController();
  final TextEditingController _mailIdController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  int _retryCount = 0;

  // API Base URL
  static const String _baseUrl = 'http://saycure.bluefoxsystems.biz/tchAPI/';

  // Email Configuration (Same as Kotlin)
  final String _fromEmail = "bluefoxmobileapps@gmail.com";
  final String _toEmail = "info@tchthalassery.com";
  final String _emailPassword = "slou xaom clnn cmxl";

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
        'Enquiry',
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
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextFieldWithTitle(
                  title: 'First Name',
                  controller: _firstNameController,
                  hintText: 'First Name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'First Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFieldWithTitle(
                  title: 'Last Name',
                  controller: _lastNameController,
                  hintText: 'Last Name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Last Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFieldWithTitle(
                  title: 'Contact Number',
                  controller: _contactNumberController,
                  hintText: 'Contact Number',
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Contact Number is required';
                    }
                    if (value.length != 10) {
                      return 'Enter valid 10-digit number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFieldWithTitle(
                  title: 'MAIL ID',
                  controller: _mailIdController,
                  hintText: 'MAIL ID',
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Mail ID is required';
                    }
                    if (!value.contains('@')) {
                      return 'Enter valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFieldWithTitle(
                  title: 'Subject',
                  controller: _subjectController,
                  hintText: 'Enter Subject',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Subject is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _buildTextFieldWithTitle(
                  title: 'Message/ Comment',
                  controller: _messageController,
                  hintText: 'Enter Message...',
                  maxLines: 5,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Message is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
        if (_isLoading) _buildLoadingOverlay(),
      ],
    );
  }

  Widget _buildTextFieldWithTitle({
    required String title,
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF009869)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Center(
      child: SizedBox(
        width: 200,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _submitEnquiry,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF009869),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            elevation: 4,
          ),
          child: const Text(
            'Submit',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.3),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF009869)),
        ),
      ),
    );
  }

  Future<void> _submitEnquiry() async {
    print('🔹 [EnquiryScreen] Starting enquiry submission');

    if (!_formKey.currentState!.validate()) {
      print('❌ [EnquiryScreen] Form validation failed');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final enquiryData = EnquiryData(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        contactNumber: _contactNumberController.text.trim(),
        mailId: _mailIdController.text.trim(),
        subject: _subjectController.text.trim(),
        message: _messageController.text.trim(),
      );

      final emailMessage = "\n\nFirst Name : ${enquiryData.firstName} \n\n" +
          "Last Name : ${enquiryData.lastName}\n\n" +
          "Contact Number : ${enquiryData.contactNumber}\n\n" +
          "MailId : ${enquiryData.mailId}\n\n" +
          "Message : ${enquiryData.message}";

      print('🔹 [EnquiryScreen] Sending email...');
      await _sendEmail(enquiryData.subject, emailMessage);

      // await _postEnquiryData(enquiryData);

    } catch (e) {
      print('❌ [EnquiryScreen] Error during enquiry submission: $e');
      _showSnackBar('Submission Failed: ${e.toString()}');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _postEnquiryData(EnquiryData enquiryData) async {
    try {
      print('🔹 [EnquiryScreen] Getting user ID from SharedPreferences');
      final userId = await _getUserId();

      enquiryData.userId = userId;

      print('📊 [EnquiryScreen] Posting enquiry data for user: $userId');
      print('🔍 [EnquiryScreen] Enquiry data: ${enquiryData.toJson()}');

      final response = await _makeApiCallWithRetry(enquiryData);
      final cleanedResponse = response.body.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');

      print('🔍 [EnquiryScreen] Raw API response: $cleanedResponse');

      final jsonResponse = json.decode(cleanedResponse);
      final code = _parseInt(jsonResponse['code']);

      print('📊 [EnquiryScreen] API response code: $code');

      if (code == 200) {
        print('✅ [EnquiryScreen] Enquiry submitted successfully');

        // Prepare and send email (same as Kotlin logic)
        final emailMessage = "\n\nFirst Name : ${enquiryData.firstName} \n\n" +
            "Last Name : ${enquiryData.lastName}\n\n" +
            "Contact Number : ${enquiryData.contactNumber}\n\n" +
            "MailId : ${enquiryData.mailId}\n\n" +
            "Message : ${enquiryData.message}";

        print('🔹 [EnquiryScreen] Sending email...');
        await _sendEmail(enquiryData.subject, emailMessage);

        _showSnackBar('Submitted Successfully');
        if (mounted) {
          Navigator.of(context).pop();
        }

      } else if (code == 195) {
        print('🔄 [EnquiryScreen] Retry required, code: 195');
        _handleRetry(enquiryData);
      } else {
        print('❌ [EnquiryScreen] Submission failed with code: $code');
        _showSnackBar('Submission Failed. Error code: $code');
      }
    } catch (e) {
      print('❌ [EnquiryScreen] Error in _postEnquiryData: $e');
      print('🔍 [EnquiryScreen] Error type: ${e.runtimeType}');
      _showSnackBar('Submission Failed: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _sendEmail(String subject, String message) async {
    try {
      print('🔹 [EnquiryScreen] Setting up email configuration');

      // Create SMTP server configuration (same as Kotlin)
      final smtpServer = gmail(_fromEmail, _emailPassword);

      // Create the email message
      final emailMessage = Message()
        ..from = Address(_fromEmail)
        ..recipients.add(_toEmail)
        ..subject = subject
        ..text = message;

      print('🔹 [EnquiryScreen] Sending email via SMTP...');

      // Send the email
      final sendReport = await send(emailMessage, smtpServer);

      print('✅ [EnquiryScreen] Email sent successfully: $sendReport');
      _showSnackBar('Enquiry Submitted Successfully');

      setState(() {
        _isLoading = false;
      });

    } catch (e) {
      print('❌ [EnquiryScreen] Error sending email: $e');

      // Handle specific email errors (same as Kotlin logic)
      if (e.toString().contains('AuthenticationFailed') ||
          e.toString().contains('535')) {
        print('❌ [EnquiryScreen] Email authentication failed');
        _showSnackBar('Email authentication failed. Please check email credentials.');
      } else if (e.toString().contains('MessagingException') ||
          e.toString().contains('550')) {
        print('❌ [EnquiryScreen] Messaging error occurred');
        _showSnackBar('Some error occurred while sending mail');
      } else {
        print('❌ [EnquiryScreen] General email error: $e');
        _showSnackBar('Failed to send email notification');
      }

      // Even if email fails, we don't want to fail the entire enquiry submission
      // since the main API call was successful
      print('⚠️ [EnquiryScreen] Email failed but enquiry was submitted');
    }
  }

  Future<String> _getUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Try different possible keys and types
      dynamic userId;

      // Try as String first
      userId = prefs.getString('userId');
      if (userId != null) {
        print('🔍 [EnquiryScreen] Found userId as String: $userId');
        return userId;
      }

      // Try as int
      final userIdInt = prefs.getInt('userId');
      if (userIdInt != null) {
        print('🔍 [EnquiryScreen] Found userId as int: $userIdInt');
        return userIdInt.toString();
      }

      // Try other possible keys
      userId = prefs.getString('user_id');
      if (userId != null) {
        print('🔍 [EnquiryScreen] Found user_id as String: $userId');
        return userId;
      }

      final userIdInt2 = prefs.getInt('user_id');
      if (userIdInt2 != null) {
        print('🔍 [EnquiryScreen] Found user_id as int: $userIdInt2');
        return userIdInt2.toString();
      }

      print('⚠️ [EnquiryScreen] No user ID found in SharedPreferences');
      return '';

    } catch (e) {
      print('❌ [EnquiryScreen] Error getting user ID: $e');
      return '';
    }
  }

  Future<http.Response> _makeApiCallWithRetry(EnquiryData enquiryData) async {
    const maxRetries = 3;

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        print('🔹 [EnquiryScreen] API call attempt $attempt');

        final response = await http.post(
          Uri.parse('${_baseUrl}Enquiry/submit'), // Adjust endpoint as needed
          headers: {
            'Content-Type': 'application/json',
          },
          body: json.encode(enquiryData.toJson()),
        );

        print('📊 [EnquiryScreen] API response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          return response;
        }

        print('❌ [EnquiryScreen] API call failed with status: ${response.statusCode}');
      } catch (e) {
        print('❌ [EnquiryScreen] API call error on attempt $attempt: $e');
      }

      if (attempt < maxRetries) {
        print('🔄 [EnquiryScreen] Retrying in 2 seconds...');
        await Future.delayed(const Duration(seconds: 2));
      }
    }

    throw Exception('Failed to submit enquiry after $maxRetries attempts');
  }

  void _handleRetry(EnquiryData enquiryData) {
    if (_retryCount < 3) {
      print('🔄 [EnquiryScreen] Retrying enquiry submission, attempt: ${_retryCount + 1}');
      _retryCount++;
      _postEnquiryData(enquiryData);
    } else {
      print('❌ [EnquiryScreen] Max retry attempts reached');
      _showSnackBar('Something went wrong. Please try again.');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: message.contains('Success') || message.contains('Sent')
              ? const Color(0xFF009869)
              : Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // Safe parsing methods
  int _parseInt(dynamic value) {
    try {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    } catch (e) {
      print('❌ [EnquiryScreen] Error parsing int: $e, value: $value');
      return 0;
    }
  }

  String _parseString(dynamic value) {
    try {
      if (value == null) return '';
      if (value is String) return value;
      return value.toString();
    } catch (e) {
      print('❌ [EnquiryScreen] Error parsing string: $e, value: $value');
      return '';
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _contactNumberController.dispose();
    _mailIdController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }
}

// Data Models
class EnquiryData {
  String userId;
  String firstName;
  String lastName;
  String contactNumber;
  String mailId;
  String subject;
  String message;

  EnquiryData({
    this.userId = '',
    required this.firstName,
    required this.lastName,
    required this.contactNumber,
    required this.mailId,
    required this.subject,
    required this.message,
  });

  Map<String, dynamic> toJson() {
    return {
      'UserId': userId,
      'FirstName': firstName,
      'LastName': lastName,
      'ContactNumber': contactNumber,
      'MailID': mailId,
      'Subject': subject,
      'Message': message,
    };
  }

  @override
  String toString() {
    return 'EnquiryData(userId: $userId, firstName: $firstName, lastName: $lastName, contactNumber: $contactNumber, mailId: $mailId, subject: $subject, message: $message)';
  }
}