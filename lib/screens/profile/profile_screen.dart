import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tchapp/screens/profile/update_profile_pic_screen.dart';
import 'package:tchapp/screens/profile/user_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String userName = "";
  late String hospitalName = "Tellicherry Co-op Hospital";
  late String userImageUrl = "";
  late String appVersion = "1.2.0";
  late String baseUrl = "http://saycure.bluefoxsystems.biz/tchAPI/"; // Update with your base URL

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserData(); // Reload when screen becomes active
  }

  Future<void> _loadUserData() async {
    print('🔹 [ProfileScreen] Loading user data from SharedPreferences');

    try {
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        userName = prefs.getString('username') ?? "Guest";
        userImageUrl = prefs.getString('image') ?? "";

        // Log the retrieved data
        print('📝 [ProfileScreen] Loaded username: $userName');
        print('📝 [ProfileScreen] Loaded image URL: $userImageUrl');
        print('📝 [ProfileScreen] User ID: ${prefs.getInt('userId')}');
        print('📝 [ProfileScreen] Mobile: ${prefs.getString('mobileNumber')}');
        print('📝 [ProfileScreen] Place: ${prefs.getString('place')}');
      });

      print('✅ [ProfileScreen] User data loaded successfully');
    } catch (e) {
      print('❌ [ProfileScreen] Error loading user data: $e');
      setState(() {
        userName = "Guest";
        userImageUrl = "";
      });
    }
  }

  String _getFullImageUrl() {
    if (userImageUrl.isEmpty || userImageUrl == "NotSet") {
      return "";
    }

    // Add cache buster to prevent caching
    final fullUrl = "${baseUrl}UserProfilePics/$userImageUrl?cache_buster=${DateTime.now().millisecondsSinceEpoch}";
    print('🔗 [ProfileScreen] Full image URL: $fullUrl');
    return fullUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            // App Bar

            // Profile Content
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Profile Photo Section
                    _buildProfilePhotoSection(),
                    // User Name
                    _buildUserName(),
                    // Hospital Name with gradient
                    _buildHospitalName(),
                    // Menu Items
                    _buildMenuItems(),
                    // Logout Button
                    _buildLogoutButton(),
                    // App Version
                    _buildAppVersion(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'TCH Booking App',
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


  // Profile Photo Section
  Widget _buildProfilePhotoSection() {
    final fullImageUrl = _getFullImageUrl();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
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
                child: fullImageUrl.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: fullImageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.account_circle,
                      size: 96,
                      color: Colors.grey,
                    ),
                  ),
                  errorWidget: (context, url, error) {
                    print('❌ [ProfileScreen] Error loading image: $error');
                    return const Icon(
                      Icons.account_circle,
                      size: 96,
                      color: Colors.grey,
                    );
                  },
                )
                    : const Icon(
                  Icons.account_circle,
                  size: 96,
                  color: Colors.grey,
                ),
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

  // User Name Widget
  Widget _buildUserName() {
    return Text(
      "Hi, $userName",
      style: const TextStyle(
        color: Colors.black,
        fontSize: 26,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // Hospital Name with Gradient
  Widget _buildHospitalName() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      child: ShaderMask(
        shaderCallback: (bounds) {
          return const LinearGradient(
            colors: [Colors.red, Colors.green],
          ).createShader(bounds);
        },
        child: Text(
          "Welcome to $hospitalName",
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // Menu Items
  Widget _buildMenuItems() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        children: [
          // Profile Details
          _buildMenuItem(
            icon: Icons.account_circle,
            title: "Profile Details",
            onTap: _onProfileDetailsPressed,
          ),
          const SizedBox(height: 12),
          // FAQ's
          _buildMenuItem(
            icon: Icons.contact_support,
            title: "FAQ's",
            onTap: _onFaqsPressed,
          ),
          const SizedBox(height: 12),
          // Contact Us
          _buildMenuItem(
            icon: Icons.support_agent,
            title: "Contact Us",
            onTap: _onContactUsPressed,
          ),
        ],
      ),
    );
  }

  // Menu Item Widget
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 26, color: Colors.black),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, size: 26, color: Colors.black),
          ],
        ),
      ),
    );
  }

  // Logout Button
  Widget _buildLogoutButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: GestureDetector(
        onTap: _onLogoutPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF009869), Color(0xFF40b793)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Logout",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.logout, color: Colors.white, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  // App Version
  Widget _buildAppVersion() {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: Text(
        "App Version $appVersion",
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 14,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  // Event Handlers
  void _onEditPhotoPressed() {
    print('📸 [ProfileScreen] Edit photo pressed');

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const UpdateProfilePicScreen()),
    );
    // Navigate to profile picture screen
    // Navigator.push(context, MaterialPageRoute(builder: (context) => UserProfilePicScreen()));
  }

  void _onProfileDetailsPressed() {
    print('👤 [ProfileScreen] Profile details pressed');
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const UserProfileScreen()),
    );
    // Navigate to user profile activity
    // Navigator.push(context, MaterialPageRoute(builder: (context) => UserProfileScreen()));
  }

  void _onFaqsPressed() {
    print('❓ [ProfileScreen] FAQs pressed');
    _showSnackBar('Coming soon...');
  }

  void _onContactUsPressed() {
    print('📞 [ProfileScreen] Contact us pressed');
    _showSnackBar('Coming soon...');
  }

  void _onLogoutPressed() {
    print('🚪 [ProfileScreen] Logout pressed');
    _showLogoutDialog();
  }

  // Helper Methods
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Logout"),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                print('❌ [ProfileScreen] Logout cancelled');
              },
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _performLogout();
              },
              child: const Text("Logout"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performLogout() async {
    print('🔹 [ProfileScreen] Performing logout...');

    try {
      final prefs = await SharedPreferences.getInstance();

      // Clear all user data
      await prefs.remove('userId');
      await prefs.remove('username');
      await prefs.remove('mobileNumber');
      await prefs.remove('houseName');
      await prefs.remove('place');
      await prefs.remove('gender');
      await prefs.remove('age');
      await prefs.remove('status');
      await prefs.remove('regNo');
      await prefs.remove('image');

      await prefs.remove('userRole');
      await prefs.setBool('isLoggedIn',false);

      print('✅ [ProfileScreen] User data cleared from SharedPreferences');

      // Navigate to login screen and clear all routes
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/login', // Replace with your login route
            (route) => false,
      );

      _showSnackBar('Logged out successfully');

    } catch (e) {
      print('❌ [ProfileScreen] Error during logout: $e');
      _showSnackBar('Error during logout');
    }
  }
}