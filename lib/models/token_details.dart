class TokenDetails {
  int tokenId;
  int tokenNo;
  ShiftTime opTime;
  String tokenTime;
  int tokenStatus;
  int tokenVersion;

  TokenDetails({
    this.tokenId = -1,
    this.tokenNo = -1,
    ShiftTime? opTime,
    this.tokenTime = '',
    this.tokenStatus = -1,
    this.tokenVersion = -1,
  }) : opTime = opTime ?? ShiftTime();

  factory TokenDetails.fromJson(Map<String, dynamic> json) {
    return TokenDetails(
      tokenId: _toInt(json['TokenId']),
      tokenNo: _toInt(json['TokenNo']),
      opTime: ShiftTime.fromJson(json['OPTime'] ?? {}),
      tokenTime: json['TokenTime']?.toString() ?? '',
      tokenStatus: _toInt(json['TokenStatus']),
      tokenVersion: _toInt(json['Version']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return -1;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? -1;
    return -1;
  }
}

class ShiftTime {
  String date;
  int timezoneType;
  String timezone;

  ShiftTime({
    this.date = '',
    this.timezoneType = 0,
    this.timezone = '',
  });

  factory ShiftTime.fromJson(Map<String, dynamic> json) {
    return ShiftTime(
      date: json['date']?.toString() ?? '',
      timezoneType: _toInt(json['timezone_type']),
      timezone: json['timezone']?.toString() ?? '',
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
