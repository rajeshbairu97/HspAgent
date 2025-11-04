import 'package:flutter/material.dart';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({Key? key}) : super(key: key);

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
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
        'AboutUs',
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
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hospital Image
          _buildHospitalImage(),

          const SizedBox(height: 16),

          // About Us Content
          _buildAboutUsContent(),

          const SizedBox(height: 12),

          // Vision and Mission Section
          _buildVisionMissionSection(),
        ],
      ),
    );
  }

  Widget _buildHospitalImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        'assets/images/hospital_image.png', // You'll need to add this asset
        width: double.infinity,
        height: 400,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: double.infinity,
            height: 200,
            color: const Color(0xFF8F8F8F),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_hospital,
                  size: 64,
                  color: Colors.white,
                ),
                SizedBox(height: 8),
                Text(
                  'Hospital Image',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAboutUsContent() {
    return const Text(
      _aboutUsText,
      style: TextStyle(
        fontSize: 14,
        color: Colors.black,
        height: 1.5,
      ),
      textAlign: TextAlign.justify,
    );
  }

  Widget _buildVisionMissionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Vision and Mission Header
        Row(
          children: [
            Image.asset(
              'assets/images/vm_iconsred.png', // You'll need to add this asset
              width: 48,
              height: 48,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.flag,
                  size: 48,
                  color: Colors.red,
                );
              },
            ),
            const SizedBox(width: 12),
            const Text(
              'Vision and Mission',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        // Vision and Mission Content
        const Text(
          _visionMissionText,
          style: TextStyle(
            fontSize: 14,
            color: Colors.black,
            height: 1.5,
          ),
          textAlign: TextAlign.justify,
        ),
      ],
    );
  }
}

// About Us Content - Replace with your actual content
const String _aboutUsText = """
Thalassery Co-operative Hospital Ltd. No. 2758, popularly known as TCH is a multi-specialty hospital situated in the heart of Thalassery town. Established in 1963, the hospital has been serving the community for over 60 years with excellent medical care and compassionate service.

Our hospital is equipped with state-of-the-art medical facilities and staffed by experienced healthcare professionals dedicated to providing the highest quality of patient care. We offer a wide range of medical services including emergency care, specialized treatments, and preventive healthcare programs.

At TCH, we believe in making quality healthcare accessible to all sections of society. Our commitment to excellence and patient-centric approach has made us one of the most trusted healthcare institutions in the region.
""";

// Vision and Mission Content - Replace with your actual content
const String _visionMissionText = """
Our Vision:
To be the leading healthcare provider in the region, recognized for excellence in medical care, patient satisfaction, and community service.

Our Mission:
• To provide comprehensive, high-quality healthcare services that are accessible and affordable to all sections of society
• To maintain the highest standards of medical ethics and professional conduct
• To continuously upgrade our facilities and services through technological advancements
• To foster a culture of compassion, respect, and dignity in patient care
• To contribute to medical education and research for the betterment of community health
• To create a supportive environment for our healthcare professionals to excel in their respective fields

We are committed to serving our community with dedication and making a positive difference in the lives of our patients.
""";