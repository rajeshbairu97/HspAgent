// screens/booking_history/widgets/view_token_dialog.dart
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../models/booking_history_model.dart';


class ViewTokenDialog extends StatefulWidget {
  final BookingHistory bookingHistory;

  const ViewTokenDialog({
    super.key,
    required this.bookingHistory,
  });

  @override
  State<ViewTokenDialog> createState() => _ViewTokenDialogState();
}

class _ViewTokenDialogState extends State<ViewTokenDialog> {
  final GlobalKey _qrKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final booking = widget.bookingHistory;
    final formattedDate = _formatDate(booking.opDate.date);
    final formattedTime = _convertTo12HourFormat(_extractTime(booking.opTime.date));

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Token Details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Token Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildDetailRow('Doctor Name', booking.doctorName),
                  _buildDetailRow('Appointment Date', formattedDate),
                  _buildDetailRow('Token No', booking.tokenNo.toString()),
                  _buildDetailRow('Token Time', formattedTime),
                  _buildDetailRow('Token ID', booking.bookingId.toString()),

                  if (booking.regNo != "0") ...[
                    const SizedBox(height: 8),
                    _buildDetailRow('Registration No', booking.regNo),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // QR Code
            RepaintBoundary(
              key: _qrKey,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: QrImageView(
                  data: booking.bookingId.toString(),
                  version: QrVersions.auto,
                  size: 180,
                  backgroundColor: Colors.white,
                ),
              ),
            ),

            //TODO Uncomment if download needed
            // const SizedBox(height: 20),
            //
            // // Download Button
            // ElevatedButton.icon(
            //   onPressed: () => _downloadQRCode(),
            //   icon: const Icon(Icons.download),
            //   label: const Text('Download Token'),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadQRCode() async {
    // Implement QR code download functionality
    // Similar to your Kotlin implementation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Download functionality to be implemented')),
    );
  }

  // Helper Methods
  String _extractTime(String timeString) {
    if (timeString.length >= 19) {
      return timeString.substring(11, 19);
    }
    return timeString;
  }

  String _formatDate(String dateString) {
    try {
      if (dateString.contains(' ')) {
        final datePart = dateString.split(' ')[0];
        return _formatSimpleDate(datePart);
      }
      return _formatSimpleDate(dateString);
    } catch (e) {
      return dateString;
    }
  }

  String _formatSimpleDate(String dateString) {
    try {
      final parts = dateString.split('-');
      if (parts.length >= 3) {
        final month = _getMonthName(int.parse(parts[1]));
        final day = parts[2];
        return '$month $day';
      }
      return dateString;
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  String _convertTo12HourFormat(String timeString) {
    try {
      if (timeString.length >= 5) {
        final timePart = timeString.substring(0, 5);
        final parts = timePart.split(':');
        if (parts.length == 2) {
          final hour = int.parse(parts[0]);
          final minute = parts[1];

          if (hour == 0) {
            return '12:$minute AM';
          } else if (hour < 12) {
            return '$hour:$minute AM';
          } else if (hour == 12) {
            return '12:$minute PM';
          } else {
            return '${hour - 12}:$minute PM';
          }
        }
      }
      return timeString;
    } catch (e) {
      return timeString;
    }
  }
}