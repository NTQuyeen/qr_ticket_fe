class PaymentResponse {
  final int id;
  final int? bookingId;
  final double amount;
  final String method;
  final String status;
  final String transactionCode;
  final String? gatewayTransactionNo;
  final String? gatewayResponseCode;
  final String? failureReason;
  final DateTime? paidAt;
  final DateTime? createdAt;

  const PaymentResponse({
    required this.id,
    this.bookingId,
    required this.amount,
    required this.method,
    required this.status,
    required this.transactionCode,
    this.gatewayTransactionNo,
    this.gatewayResponseCode,
    this.failureReason,
    this.paidAt,
    this.createdAt,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) {
    return PaymentResponse(
      id: (json['id'] as num).toInt(),
      bookingId: (json['bookingId'] as num?)?.toInt(),
      amount: (json['amount'] as num).toDouble(),
      method: json['method'] as String? ?? 'VNPAY',
      status: json['status'] as String? ?? 'PENDING',
      transactionCode: json['transactionCode'] as String? ?? '',
      gatewayTransactionNo: json['gatewayTransactionNo'] as String?,
      gatewayResponseCode: json['gatewayResponseCode'] as String?,
      failureReason: json['failureReason'] as String?,
      paidAt: json['paidAt'] == null
          ? null
          : DateTime.tryParse(json['paidAt'].toString()),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.tryParse(json['createdAt'].toString()),
    );
  }
}
