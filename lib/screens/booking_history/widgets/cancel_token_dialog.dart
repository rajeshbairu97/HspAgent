// screens/booking_history/widgets/cancel_token_dialog.dart
import 'package:flutter/material.dart';

import '../../../models/booking_history_model.dart';

class CancelTokenDialog extends StatelessWidget {
  final BookingHistory bookingHistory;
  final VoidCallback onCancelConfirmed;

  const CancelTokenDialog({
    super.key,
    required this.bookingHistory,
    required this.onCancelConfirmed,
  });

  @override
  Widget build(BuildContext context) {
    final formattedDate = _formatDate(bookingHistory.opDate.date);
    final formattedTime = _convertTo12HourFormat(_extractTime(bookingHistory.opTime.date));

    return AlertDialog(
      title: const Text(
        'Cancel Token',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Are you sure you want to cancel this token?',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Token Date', formattedDate),
          _buildDetailRow('Token Time', formattedTime),
          _buildDetailRow('Token Number', bookingHistory.tokenNo.toString()),
          const SizedBox(height: 8),
          const Text(
            'This action cannot be undone.',
            style: TextStyle(color: Colors.red, fontSize: 14),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'No',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onCancelConfirmed();
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Yes, Cancel'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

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