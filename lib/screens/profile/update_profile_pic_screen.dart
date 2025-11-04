import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as img;

class UpdateProfilePicScreen extends StatefulWidget {
  const UpdateProfilePicScreen({super.key});

  @override
  State<UpdateProfilePicScreen> createState() => _UpdateProfilePicScreenState();
}

class _UpdateProfilePicScreenState extends State<UpdateProfilePicScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;
  String _imagePath = '';
  bool _isLoading = false;
  bool _isUploading = false;
  bool _imageSelectedFlag = false;
  bool _showSizeError = false;
  late String _baseUrl = 'http://saycure.bluefoxsystems.biz/tchAPI/';

  @override
  void initState() {
    super.initState();
    _loadCurrentImage();
  }

  Future<void> _loadCurrentImage() async {
    print('🔹 [UpdateProfilePic] Loading current profile image');

    try {
      final prefs = await SharedPreferences.getInstance();
      final imageUrl = prefs.getString('image') ?? '';

      if (imageUrl.isNotEmpty && imageUrl != "NotSet") {
        setState(() {
          // Image will be loaded via CachedNetworkImage in the UI
        });
        print('✅ [UpdateProfilePic] Current image URL loaded: $imageUrl');
      } else {
        print('ℹ️ [UpdateProfilePic] No current profile image found');
      }
    } catch (e) {
      print('❌ [UpdateProfilePic] Error loading current image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Main Content
            Column(
              children: [
                // App Bar
                _buildAppBar(),
                // Content
                Expanded(
                  child: _buildContent(),
                ),
              ],
            ),
            // Loading Overlay
            if (_isUploading) _buildLoadingOverlay(),
          ],
        ),
      ),
    );
  }

  // App Bar Widget
  Widget _buildAppBar() {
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
            onPressed: _onBackPressed,
          ),
          // Spacer
          const Spacer(),
          // Logo and Title
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: AssetImage('assets/images/tch_logo_1.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "TCH Booking",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Empty space for balance
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // Main Content
  Widget _buildContent() {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          // Profile Photo Section
          _buildProfilePhotoSection(),
          // Size Error Message
          if (_showSizeError) _buildSizeErrorText(),
          // Update Button
          _buildUpdateButton(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Profile Photo Section
  Widget _buildProfilePhotoSection() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Profile Photo Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(80),
            ),
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(80),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(80),
                child: _buildProfileImage(),
              ),
            ),
          ),
          // Edit Icon
          Positioned(
            bottom: 8,
            right: 8,
            child: GestureDetector(
              onTap: _onEditPhotoPressed,
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 18,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Profile Image Widget
  Widget _buildProfileImage() {
    if (_selectedImage != null) {
      // Show selected image
      return Image.file(
        _selectedImage!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultProfileIcon();
        },
      );
    } else {
      // Show current profile image or default icon
      return FutureBuilder<SharedPreferences>(
        future: SharedPreferences.getInstance(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final prefs = snapshot.data!;
            final imageUrl = prefs.getString('image') ?? '';

            if (imageUrl.isNotEmpty && imageUrl != "NotSet") {
              final fullImageUrl = '${_baseUrl}UserProfilePics/$imageUrl?cache_buster=${DateTime.now().millisecondsSinceEpoch}';
              return CachedNetworkImage(
                imageUrl: fullImageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildDefaultProfileIcon(),
                errorWidget: (context, url, error) => _buildDefaultProfileIcon(),
              );
            }
          }
          return _buildDefaultProfileIcon();
        },
      );
    }
  }

  // Default Profile Icon
  Widget _buildDefaultProfileIcon() {
    return const Icon(
      Icons.account_circle,
      size: 96,
      color: Colors.grey,
    );
  }

  // Size Error Text
  Widget _buildSizeErrorText() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: const Text(
        "Image Size Exceeds 2 MB! \nPlease select image size less than 2MB",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.red,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Update Button
  Widget _buildUpdateButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
      child: ElevatedButton(
        onPressed: _onUpdatePressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF009869),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          minimumSize: const Size(200, 48),
        ),
        child: const Text(
          "Update",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Loading Overlay
  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF009869)),
        ),
      ),
    );
  }

  // Event Handlers
  void _onBackPressed() {
    print('🔹 [UpdateProfilePic] Back button pressed');
    Navigator.pop(context);
  }

  void _onUpdatePressed() {
    print('🔹 [UpdateProfilePic] Update button pressed');
    _postUpdateImage();
  }

  void _onEditPhotoPressed() {
    print('🔹 [UpdateProfilePic] Edit photo pressed');
    _requestStoragePermission();
  }

  // Storage Permission Handling
  // Storage Permission Handling
  Future<void> _requestStoragePermission() async {
    print('🔹 [UpdateProfilePic] Requesting storage permission');

    try {
      PermissionStatus status;

      if (Platform.isAndroid) {
        // For Android, we'll try the new photos permission first (Android 13+)
        // and fall back to storage permission if needed
        status = await Permission.photos.status;

        if (!status.isGranted) {
          status = await Permission.photos.request();
        }

        // If photos permission is not available (older Android), use storage
        if (status.isPermanentlyDenied || status.isDenied) {
          status = await Permission.storage.request();
        }
      } else if (Platform.isIOS) {
        // iOS - use photos permission
        status = await Permission.photos.request();
      } else {
        // Other platforms - use storage permission
        status = await Permission.storage.request();
      }

      print('📋 [UpdateProfilePic] Permission status: $status');

      if (status.isGranted) {
        print('✅ [UpdateProfilePic] Permission granted');
        _openGallery();
      } else if (status.isDenied) {
        print('❌ [UpdateProfilePic] Permission denied');
        _showSnackBar('Permission denied. Please allow access to photos.');
      } else if (status.isPermanentlyDenied) {
        print('❌ [UpdateProfilePic] Permission permanently denied');
        _showSnackBar('Permission permanently denied. Please enable it in app settings.');
        // Optionally open app settings
        await openAppSettings();
      }
    } catch (e) {
      print('❌ [UpdateProfilePic] Error requesting permission: $e');
      _showSnackBar('Error requesting permission');
    }
  }

  // Open Gallery
  Future<void> _openGallery() async {
    print('🔹 [UpdateProfilePic] Opening gallery');

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );

      if (image != null) {
        print('✅ [UpdateProfilePic] Image selected: ${image.path}');
        await _handleImageSelection(File(image.path));
      } else {
        print('ℹ️ [UpdateProfilePic] No image selected');
      }
    } catch (e) {
      print('❌ [UpdateProfilePic] Error picking image: $e');
      _showSnackBar('Error selecting image: $e');
    }
  }

  // Handle Image Selection
  Future<void> _handleImageSelection(File imageFile) async {
    print('🔹 [UpdateProfilePic] Handling image selection');

    try {
      // Check image size
      final fileSize = await imageFile.length();
      print('📊 [UpdateProfilePic] Image size: ${fileSize / 1024 / 1024} MB');

      if (fileSize > 2 * 1024 * 1024) { // 2MB limit
        print('❌ [UpdateProfilePic] Image size exceeds 2MB');
        setState(() {
          _showSizeError = true;
          _imageSelectedFlag = false;
          _selectedImage = null;
        });
        _showSnackBar('Image size exceeds 2MB. Please select a smaller image.');
        return;
      }

      // Image is within size limit
      setState(() {
        _selectedImage = imageFile;
        _imagePath = imageFile.path;
        _showSizeError = false;
        _imageSelectedFlag = true;
      });

      print('✅ [UpdateProfilePic] Image selected successfully');
    } catch (e) {
      print('❌ [UpdateProfilePic] Error handling image selection: $e');
      _showSnackBar('Error processing image: $e');
    }
  }

  // API Call to Update Profile Picture
  Future<void> _postUpdateImage() async {
    if (!_imageSelectedFlag) {
      _showSnackBar('Please select a valid image');
      return;
    }

    print('🔹 [UpdateProfilePic] Starting image upload');

    try {
      setState(() {
        _isUploading = true;
      });

      final prefs = await SharedPreferences.getInstance();
      final phoneNo = prefs.getString('mobileNumber') ?? '';
      final userId = prefs.getInt('userId') ?? -1;

      if (phoneNo.isEmpty || userId == -1) {
        _showSnackBar('User not logged in');
        return;
      }

      // Prepare image for upload
      final compressedImage = await _compressImageIfNeeded(_selectedImage!);

      // Create multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${_baseUrl}UpdateProfilePic.php'),
      );

      // Add image file
      final fileStream = http.ByteStream(compressedImage.openRead());
      final fileLength = await compressedImage.length();

      final multipartFile = http.MultipartFile(
        'uploadfile',
        fileStream,
        fileLength,
        filename: 'profile_image.jpg',
      );

      request.files.add(multipartFile);

      // Add other fields
      request.fields['Phone'] = phoneNo;
      request.fields['UserId'] = userId.toString();

      print('📤 [UpdateProfilePic] Uploading image...');
      print('   - Phone: $phoneNo');
      print('   - UserId: $userId');
      print('   - File size: ${fileLength / 1024} KB');

      final response = await request.send();
      final responseData = await response.stream.bytesToString();

      print('✅ [UpdateProfilePic] Upload completed. Status: ${response.statusCode}');
      print('📦 [UpdateProfilePic] Raw response: $responseData');

      // Handle BOM/UTF-8 issues
      String cleanedResponse = responseData.trimLeft().replaceFirst(RegExp(r'^\uFEFF'), '');

      final Map<String, dynamic> jsonResponse = json.decode(cleanedResponse);
      final updateResponse = UpdateImageResponse.fromJson(jsonResponse);

      print('📊 [UpdateProfilePic] Response code: ${updateResponse.code}');
      print('📊 [UpdateProfilePic] Response message: ${updateResponse.message}');

      if (updateResponse.code == 200) {
        // Update local storage with new image URL
        await prefs.setString('image', updateResponse.imageUrl);
        _showSnackBar('Profile picture updated successfully');
        Navigator.pop(context);
      } else if (updateResponse.code == 195) {
        _retryApiCall();
      } else {
        _showSnackBar('Failed to update profile picture: ${updateResponse.message}');
      }
    } catch (e) {
      print('❌ [UpdateProfilePic] Error uploading image: $e');
      _showSnackBar('Error uploading image: $e');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  // Image Compression
  Future<File> _compressImageIfNeeded(File imageFile) async {
    print('🔧 [UpdateProfilePic] Checking if image needs compression');

    final fileSize = await imageFile.length();

    // If image is already under 100KB, return as is
    if (fileSize <= 100 * 1024) {
      print('ℹ️ [UpdateProfilePic] Image size is under 100KB, no compression needed');
      return imageFile;
    }

    print('🔧 [UpdateProfilePic] Compressing image from ${fileSize / 1024} KB');

    try {
      // Read image
      final imageBytes = await imageFile.readAsBytes();
      final originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        print('❌ [UpdateProfilePic] Failed to decode image');
        return imageFile;
      }

      // Compress with quality reduction
      int quality = 90;
      List<int> compressedBytes = img.encodeJpg(originalImage, quality: quality);

      // Reduce quality until under 100KB or quality reaches 0
      while (compressedBytes.length > 100 * 1024 && quality > 10) {
        quality -= 10;
        compressedBytes = img.encodeJpg(originalImage, quality: quality);
        print('🔧 [UpdateProfilePic] Compression attempt: quality $quality, size ${compressedBytes.length / 1024} KB');
      }

      // Create temporary file with compressed image
      final tempDir = Directory.systemTemp;
      final tempFile = File('${tempDir.path}/compressed_profile_image.jpg');
      await tempFile.writeAsBytes(compressedBytes);

      print('✅ [UpdateProfilePic] Image compressed to ${compressedBytes.length / 1024} KB');
      return tempFile;
    } catch (e) {
      print('❌ [UpdateProfilePic] Error compressing image: $e');
      return imageFile; // Return original if compression fails
    }
  }

  // Retry Logic
  int _apiRetryCount = 0;

  void _retryApiCall() {
    if (_apiRetryCount < 3) {
      _apiRetryCount++;
      print('🔄 [UpdateProfilePic] Retrying API call ($_apiRetryCount/3)');
      _postUpdateImage();
    } else {
      _showSnackBar('Server is taking longer than expected. Please try again later.');
      _apiRetryCount = 0;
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

// Data Models
class UpdateImageResponse {
  final int code;
  final String message;
  final String imageUrl;

  UpdateImageResponse({
    this.code = 195,
    this.message = "",
    this.imageUrl = "",
  });

  factory UpdateImageResponse.fromJson(Map<String, dynamic> json) {
    return UpdateImageResponse(
      code: _parseInt(json['code']) ?? 195,
      message: json['message'] as String? ?? "",
      imageUrl: json['ImageURL'] as String? ?? "",
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}

