class VerifyOtpRequest {
  final String mobileNumber;
  final String code;
  final String deviceId;

  const VerifyOtpRequest({
    required this.mobileNumber,
    required this.code,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() => {'mobileNumber': mobileNumber, 'code': code, 'deviceId': deviceId};
}
