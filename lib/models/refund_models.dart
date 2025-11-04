// models/refund_models.dart
class RefundResponse {
  final bool status;
  final String message;
  final String? refundId;
  final String? reason;

  RefundResponse({
    required this.status,
    required this.message,
    this.refundId,
    this.reason,
  });

  factory RefundResponse.fromJson(Map<String, dynamic> json) {
    return RefundResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      refundId: json['refund_id'],
      reason: json['reason'],
    );
  }
}

class RefundStatus {
  final bool? status;
  final List<RefundDetail> refunds;

  RefundStatus({
    this.status,
    required this.refunds,
  });

  factory RefundStatus.fromJson(Map<String, dynamic> json) {
    final List<dynamic> refundsList = json['refunds'] ?? [];
    return RefundStatus(
      status: json['status'] as bool?,
      refunds: refundsList.map((item) => RefundDetail.fromJson(item)).toList(),
    );
  }

  @override
  String toString() {
    return 'RefundStatus{status: $status, refunds: $refunds}';
  }
}

// RefundDetail model
class RefundDetail {
  final String? refundStatus;
  final String? refundId;
  final String? refundAmount;
  final String? refundDate;

  RefundDetail({
    this.refundStatus,
    this.refundId,
    this.refundAmount,
    this.refundDate,
  });

  factory RefundDetail.fromJson(Map<String, dynamic> json) {
    return RefundDetail(
      refundStatus: json['refund_status'] as String?,
      refundId: json['refund_id'] as String?,
      refundAmount: json['refund_amount'] as String?,
      refundDate: json['refund_date'] as String?,
    );
  }

  @override
  String toString() {
    return 'RefundDetail{refundStatus: $refundStatus, refundId: $refundId, refundAmount: $refundAmount, refundDate: $refundDate}';
  }
}