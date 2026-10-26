class VerifyOtpRequest {
  final String mobileNumber;
  final String code;
  final String deviceId;
  final Map<String, dynamic> deviceInfo;

  const VerifyOtpRequest({
    required this.mobileNumber,
    required this.code,
    required this.deviceId,
    this.deviceInfo = const {},
  });

  Map<String, dynamic> toJson() => {
    'mobileNumber': mobileNumber,
    'code': code,
    'deviceId': deviceId,
    ...deviceInfo,
  };
}
