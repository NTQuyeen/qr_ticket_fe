import '../../../bookings/data/models/booking_response.dart';

class VnpayCreateUrlResponse {
  final int paymentId;
  final int bookingId;
  final String transactionCode;
  final String paymentUrl;
  final String returnUrl;
  final DateTime? expiresAt;

  const VnpayCreateUrlResponse({
    required this.paymentId,
    required this.bookingId,
    required this.transactionCode,
    required this.paymentUrl,
    required this.returnUrl,
    this.expiresAt,
  });

  factory VnpayCreateUrlResponse.fromJson(Map<String, dynamic> json) {
    return VnpayCreateUrlResponse(
      paymentId: (json['paymentId'] as num).toInt(),
      bookingId: (json['bookingId'] as num).toInt(),
      transactionCode: json['transactionCode'] as String,
      paymentUrl: json['paymentUrl'] as String,
      returnUrl: json['returnUrl'] as String,
      expiresAt: json['expiresAt'] == null
          ? null
          : DateTime.tryParse(json['expiresAt'].toString()),
    );
  }
}

class VnpayVerifyResponse {
  final bool success;
  final String? responseCode;
  final String message;
  final BookingResponse? booking;

  const VnpayVerifyResponse({
    required this.success,
    this.responseCode,
    required this.message,
    this.booking,
  });

  factory VnpayVerifyResponse.fromJson(Map<String, dynamic> json) {
    return VnpayVerifyResponse(
      success: json['success'] as bool? ?? false,
      responseCode: json['responseCode'] as String?,
      message: json['message'] as String? ?? '',
      booking: json['booking'] is Map
          ? BookingResponse.fromJson(
              Map<String, dynamic>.from(json['booking'] as Map),
            )
          : null,
    );
  }
}
