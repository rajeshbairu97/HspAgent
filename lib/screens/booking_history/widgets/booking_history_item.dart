// screens/booking_history/widgets/booking_history_item.dart
import 'package:flutter/material.dart';
import '../../../models/booking_history_model.dart';

class BookingHistoryItem extends StatefulWidget {
  final BookingHistory bookingHistory;
  final Function(BookingHistory, int) onCancelClicked;
  final Function(BookingHistory) onRepeatBookingClicked;
  final Function(BookingHistory) onCheckRefundStatusClicked;

  const BookingHistoryItem({
    super.key,
    required this.bookingHistory,
    required this.onCancelClicked,
    required this.onRepeatBookingClicked,
    required this.onCheckRefundStatusClicked,
  });

  @override
  State<BookingHistoryItem> createState() => _BookingHistoryItemState();
}

class _BookingHistoryItemState extends State<BookingHistoryItem> {
  @override
  Widget build(BuildContext context) {
    final booking = widget.bookingHistory;

    // Extract date and time
    final tokenDate = _extractDate(booking.opDate.date);
    final tokenTime = _extractTime(booking.opTime.date);
    final formattedDate = _formatDate(booking.opDate.date);
    final formattedTime = _convertTo12HourFormat(_extractTime(booking.opTime.date));

    // Determine card background and status
    final (backgroundColor, statusText, showCancelButton, showRefundButton) = _getTokenStatus(booking);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: backgroundColor,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date and Time Row
              _buildDateTimeRow(formattedDate, formattedTime),

              const SizedBox(height: 12),

              // Patient Name
              _buildDetailRow('Patient Name', booking.patientName),

              // Doctor Name/Reg No
              _buildDoctorRow(booking),

              const SizedBox(height: 12),

              // Token Details Card
              _buildTokenDetailsCard(booking, statusText, showCancelButton, showRefundButton),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimeRow(String date, String time) {
    return Row(
      children: [
        Expanded(
          child: _buildDetailItem('Token Date', date),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildDetailItem('Token Time', time),
        ),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorRow(BookingHistory booking) {
    final isFromAdmin = false; // You can pass this as parameter if needed

    if (isFromAdmin && booking.regNo != "0") {
      return _buildDetailRow('Reg No', booking.regNo);
    } else {
      return _buildDetailRow('Doctor Name', booking.doctorName);
    }
  }

  Widget _buildTokenDetailsCard(
      BookingHistory booking,
      String statusText,
      bool showCancelButton,
      bool showRefundButton
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Token Number
          Row(
            children: [
              const Text(
                'Token No: ',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              Text(
                booking.tokenNo.toString(),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Status and Actions
          Row(
            children: [
              // Status
              Expanded(
                child: Row(
                  children: [
                    const Text(
                      'Token Status: ',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      statusText,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Action Buttons
              if (showCancelButton) ...[
                _buildActionButton(
                  'Cancel',
                  Colors.red,
                      () => widget.onCancelClicked(booking, 1),
                ),
                const SizedBox(width: 8),
              ],

              _buildActionButton(
                'View',
                Colors.blue,
                    () => widget.onCancelClicked(booking, 2),
              ),

              if (showRefundButton) ...[
                const SizedBox(width: 8),
                _buildActionButton(
                  'Refund Status',
                  Colors.blue,
                      () => widget.onCheckRefundStatusClicked(booking),
                ),
              ],
            ],
          ),

          //TODO Uncomment to add Book New Token button
          // Repeat Booking Button
          // if (!_isFromAdmin()) // Condition based on your logic
          //   Align(
          //     alignment: Alignment.centerRight,
          //     child: TextButton.icon(
          //       onPressed: () => widget.onRepeatBookingClicked(booking),
          //       style: TextButton.styleFrom(
          //         foregroundColor: Colors.white,
          //         backgroundColor: Colors.black.withOpacity(0.3),
          //       ),
          //       icon: const Icon(Icons.replay_circle_filled, size: 20),
          //       label: const Text('Book New Token'),
          //     ),
          //   ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, Color color, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 14,
          decoration: TextDecoration.underline,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Helper Methods
  String _extractDate(String dateString) {
    if (dateString.length >= 10) {
      return dateString.substring(0, 10);
    }
    return dateString;
  }

  String _extractTime(String timeString) {
    if (timeString.length >= 19) {
      return timeString.substring(11, 19);
    }
    return timeString;
  }

  String _formatDate(String dateString) {
    try {
      final inputFormat = 'yyyy-MM-dd HH:mm:ss.SSSSSS';
      final outputFormat = 'MMM dd';

      // Handle the date parsing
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

  (LinearGradient, String, bool, bool) _getTokenStatus(BookingHistory booking) {
    if (booking.isCancelled == 1) {
      return (
      const LinearGradient(
        colors: [Color(0xFFEF5350), Color(0xFFE57373)],
      ),
      'Cancelled',
      false,
      true
      );
    } else if (booking.isCancelled == 2) {
      return (
      const LinearGradient(
        colors: [Color(0xFFEF5350), Color(0xFFE57373)],
      ),
      'Cancelled by Hospital',
      false,
      true
      );
    } else if (_isTokenExpired(booking.opDate.date)) {
      return (
      const LinearGradient(
        colors: [Colors.teal, Colors.green],
      ),
      'Expired',
      false,
      false
      );
    } else {
      final showCancel = booking.topdOprId == "E";
      return (
      const LinearGradient(
        colors: [Colors.teal, Colors.green],
      ),
      'Booked',
      showCancel,
      false
      );
    }
  }

  bool _isTokenExpired(String tokenDate) {
    try {
      final today = DateTime.now();
      final todayFormatted = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final tokenDateFormatted = tokenDate.length >= 10 ? tokenDate.substring(0, 10) : tokenDate;

      return tokenDateFormatted.compareTo(todayFormatted) < 0;
    } catch (e) {
      return false;
    }
  }

  bool _isFromAdmin() {
    // Implement based on your logic
    return false;
  }
}