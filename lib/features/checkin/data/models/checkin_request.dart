class CheckInRequest {
  final String qrToken;

  const CheckInRequest({required this.qrToken});

  Map<String, dynamic> toJson() {
    return {'qrToken': qrToken};
  }
}
