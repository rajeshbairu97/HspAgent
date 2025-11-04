import 'package:flutter/material.dart';
import '../models/token_details.dart';
import 'package:intl/intl.dart';

class TokenCard extends StatelessWidget {
  final TokenDetails token;
  final VoidCallback onSelect;

  const TokenCard({Key? key, required this.token, required this.onSelect})
      : super(key: key);

  String _convertTo12(String timeString) {
    try {
      final inputFormat = DateFormat("HH:mm");
      final date = inputFormat.parse(timeString);
      return DateFormat("hh:mm a").format(date);
    } catch (_) {
      return timeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final opTime = _convertTo12(token.opTime.date.substring(11, 16));

    return Card(
      elevation: 3,
      margin: const EdgeInsets.all(3),
      child: InkWell(
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Token No"),
              Text(
                token.tokenNo.toString(),
                style: const TextStyle(fontSize: 34, color: Colors.black87),
              ),
              const SizedBox(height: 6),
              Text(
                opTime,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
