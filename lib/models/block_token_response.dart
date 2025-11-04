// block_token_response.dart
class BlockTokenResponse {
  final int code;
  final String message;
  final String bookingId;

  BlockTokenResponse({
    required this.code,
    required this.message,
    required this.bookingId,
  });

  factory BlockTokenResponse.fromJson(Map<String, dynamic> json) {
    return BlockTokenResponse(
      code: json['code'] ?? 195,
      message: json['message'] ?? '',
      bookingId: json['BookingId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      'BookingId': bookingId,
    };
  }
}