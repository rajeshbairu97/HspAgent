class BookTokenResponse {
  final int code;
  final String message;
  final String bookingId;

  BookTokenResponse({
    this.code = 195,
    this.message = '',
    this.bookingId = '',
  });

  factory BookTokenResponse.fromJson(Map<String, dynamic> json) {
    return BookTokenResponse(
      code: json['code'] ?? 195,
      message: json['message'] ?? '',
      bookingId: json['BookingId'] ?? '',
    );
  }
}
