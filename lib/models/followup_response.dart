class FollowUpResponse {
  final int code;
  final String message;
  final String followupDate;
  final String lastVisit;

  FollowUpResponse({
    required this.code,
    required this.message,
    required this.followupDate,
    required this.lastVisit,
  });

  factory FollowUpResponse.fromJson(Map<String, dynamic> json) {
    return FollowUpResponse(
      code: json['code'] ?? 195,
      message: json['message'] ?? '',
      followupDate: json['followupDate'] ?? '',
      lastVisit: json['lastVisit'] ?? '',
    );
  }
}