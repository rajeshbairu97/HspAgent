import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../models/booking_data.dart';


class BookingDoneScreen extends StatefulWidget {
  const BookingDoneScreen({super.key});

  @override
  State<BookingDoneScreen> createState() => _BookingDoneScreenState();
}

class _BookingDoneScreenState extends State<BookingDoneScreen> {
  final GlobalKey _qrKey = GlobalKey();
  bool _isDownloading = false;

  @override
  void initState() {
    super.initState();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _showRatingPopup();
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ✅ Success Animation
              _buildSuccessAnimation(),

              // ✅ Booking Details Card
              _buildBookingDetailsCard(),

              // ✅ Download Button
              _buildDownloadButton(),

              // ✅ Go to Home Button
              _buildGoToHomeButton(),

              // ✅ Important Points
              _buildImportantPoints(),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ Success Animation Widget
  Widget _buildSuccessAnimation() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // You can use Lottie animation here
          // For now using a simple success icon
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green, width: 4),
            ),
            child: const Icon(
              Icons.check,
              size: 80,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 16),
          // Shimmer effect for title
          _buildShimmerTitle(),
        ],
      ),
    );
  }

  // ✅ Shimmer Title (similar to your Kotlin implementation)
  Widget _buildShimmerTitle() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1500),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: const Text(
            'Booking Done',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.blue, // primary color
            ),
          ),
        );
      },
    );
  }

  // ✅ Booking Details Card
  Widget _buildBookingDetailsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Doctor Name
          _buildDetailRow(
            label: 'Doctor Name',
            value: BookingData.selectedDoctor?.doctorName ?? 'N/A',
          ),
          const SizedBox(height: 12),

          // Appointment Date
          _buildDetailRow(
            label: 'Appointment Date',
            value: BookingData.selectedDateFormatted,
          ),
          const SizedBox(height: 12),

          // Token No
          _buildDetailRow(
            label: 'Token No',
            value: BookingData.selectedToken?.tokenNo.toString() ?? 'N/A',
          ),
          const SizedBox(height: 12),

          // Token Time
          _buildDetailRow(
            label: 'Token Time',
            value: BookingData.selectedToken?.tokenTime ?? 'N/A',
          ),
          const SizedBox(height: 12),

          // Token Id
          _buildDetailRow(
            label: 'Token Id',
            value: BookingData.bookingId ?? 'N/A',
          ),
          const SizedBox(height: 20),

          // QR Code
          _buildQRCode(),
        ],
      ),
    );
  }

  // ✅ Detail Row Widget
  Widget _buildDetailRow({required String label, required String value}) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
              fontSize: 16,
            ),
          ),
        ),
        const Text(
          ':',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ✅ QR Code Widget
  Widget _buildQRCode() {
    final tokenId = BookingData.bookingId ?? 'N/A';

    return RepaintBoundary(
      key: _qrKey,
      child: Container(
        width: 200,
        height: 200,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: QrImageView(
          data: tokenId,
          version: QrVersions.auto,
          size: 200.0,
          backgroundColor: Colors.white,
          eyeStyle: const QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: Colors.black,
          ),
          dataModuleStyle: const QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildDownloadButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextButton(
        onPressed: null,
        child: Text(
          'You can open this token from Booking History',
          style: TextStyle(
            color: Colors.blue,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  // ✅ Download Button
  // Widget _buildDownloadButton() {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 16),
  //     child: TextButton(
  //       onPressed: _isDownloading ? null : _downloadQRCode,
  //       child: Text(
  //         'Download Token',
  //         style: TextStyle(
  //           color: Colors.blue,
  //           decoration: TextDecoration.underline,
  //           fontSize: 16,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // ✅ Go to Home Button
  Widget _buildGoToHomeButton() {
    return Container(
      width: 200,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ElevatedButton(
        onPressed: _goToHome,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Go to Home',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }

  // ✅ Important Points
  Widget _buildImportantPoints() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPoint(
            '1. അടിയന്തിര സാഹചര്യങ്ങളിൽ പരിശോധന സമയത്തിൽ മാറ്റം വന്നേക്കാം- ദയവായി സഹകരിക.',
          ),
          const SizedBox(height: 8),
          _buildPoint(
            '2. ഡോക്ടർമാർ എമർജൻസി ലീവാണെങ്കിൽ ടോക്കൺ റദ്ദാവുകയും തുക അക്കൗണ്ടിലേക്ക് റീഫണ്ട് ലഭിക്കുകയും ചെയ്യുന്നതാണ്.',
          ),
          const SizedBox(height: 8),
          _buildPoint(
            '3. ടോക്കൺ ബുക്ക് ചെയ്യുമ്പോൾ ലഭിക്കുന്ന QR കോഡ്,  നേരിട്ട് ഡോക്ടറുടെ OP യിൽ കാണിച്ച് രജിസ്‌ട്രേഷൻ നടത്തേണ്ടതാണ്.',
          ),
        ],
      ),
    );
  }

  Widget _buildPoint(String text) {
    return Text(
      text,
      style: TextStyle(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : Colors.black87,
        fontSize: 16,
        fontWeight: FontWeight.bold,
        height: 1.4,
      ),
      textAlign: TextAlign.justify,
    );
  }

  // ✅ Download QR Code Function
  // Future<void> _downloadQRCode() async {
  //   setState(() {
  //     _isDownloading = true;
  //   });
  //
  //   try {
  //     // Check storage permission
  //     final status = await Permission.storage.status;
  //     if (!status.isGranted) {
  //       final result = await Permission.storage.request();
  //       if (!result.isGranted) {
  //         _showSnackBar('Storage permission denied');
  //         return;
  //       }
  //     }
  //
  //     // Capture the QR code as image
  //     final RenderRepaintBoundary boundary =
  //     _qrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
  //     final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
  //     final ByteData? byteData =
  //     await image.toByteData(format: ui.ImageByteFormat.png);
  //     final Uint8List pngBytes = byteData!.buffer.asUint8List();
  //
  //     // Save to gallery
  //     final result = await ImageGallerySaver.saveImage(
  //       pngBytes,
  //       quality: 100,
  //       name: "${DateTime.now().millisecondsSinceEpoch}.png",
  //     );
  //
  //     if (result['isSuccess']) {
  //       _showSnackBar('Saved to Gallery');
  //     } else {
  //       _showSnackBar('Failed to save image');
  //     }
  //
  //     // Alternative: Share the image
  //     // await Share.shareXFiles([XFile.fromData(pngBytes, mimeType: 'image/png')]);
  //
  //   } catch (e) {
  //     print('Download error: $e');
  //     _showSnackBar('Failed to download image');
  //   } finally {
  //     setState(() {
  //       _isDownloading = false;
  //     });
  //   }
  // }

  // ✅ Go to Home Function
  void _goToHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  // ✅ Show Rating Popup (similar to your Kotlin implementation)
  // void _showRatingPopup() {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Rate Our App'),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           const Text('How would you rate your experience?'),
  //           const SizedBox(height: 16),
  //           RatingBar.builder(
  //             initialRating: 0,
  //             minRating: 1,
  //             direction: Axis.horizontal,
  //             allowHalfRating: false,
  //             itemCount: 5,
  //             itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
  //             itemBuilder: (context, _) => const Icon(
  //               Icons.star,
  //               color: Colors.amber,
  //             ),
  //             onRatingUpdate: (rating) {
  //               // Rating updated
  //             },
  //           ),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //           },
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //             _handleRatingSubmission();
  //           },
  //           child: const Text('Submit'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // ✅ Handle Rating Submission
  void _handleRatingSubmission() async {
    // For demo, we'll just show a thank you message
    // In real app, you would check the rating and redirect to Play Store if >= 4

    _showSnackBar('Thank you for your feedback!');

    // Example: Redirect to Play Store for ratings >= 4
    // const packageName = 'your.package.name';
    // final url = Uri.parse('market://details?id=$packageName');
    // if (await canLaunchUrl(url)) {
    //   await launchUrl(url);
    // } else {
    //   final webUrl = Uri.parse('https://play.google.com/store/apps/details?id=$packageName');
    //   if (await canLaunchUrl(webUrl)) {
    //     await launchUrl(webUrl);
    //   }
    // }
  }

  // ✅ Helper function to show snackbar
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ✅ Custom Rating Bar Widget (since Flutter doesn't have built-in RatingBar)
class RatingBar extends StatefulWidget {
  final int itemCount;
  final double initialRating;
  final bool allowHalfRating;
  final Function(double) onRatingUpdate;
  final Widget Function(BuildContext, int) itemBuilder;

  const RatingBar({
    super.key,
    required this.itemCount,
    required this.initialRating,
    required this.allowHalfRating,
    required this.onRatingUpdate,
    required this.itemBuilder,
  });

  @override
  State<RatingBar> createState() => _RatingBarState();
}

class _RatingBarState extends State<RatingBar> {
  double _currentRating = 0;

  @override
  void initState() {
    super.initState();
    _currentRating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.itemCount, (index) {
        return GestureDetector(
          onTap: () {
            setState(() {
              _currentRating = index + 1.0;
            });
            widget.onRatingUpdate(_currentRating);
          },
          child: widget.itemBuilder(context, index),
        );
      }),
    );
  }
}