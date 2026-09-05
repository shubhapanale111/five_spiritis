class SendOtpRequest {
  final String mobileNumber;
  final String deviceId;

  const SendOtpRequest({required this.mobileNumber, required this.deviceId});

  Map<String, dynamic> toJson() => {'mobileNumber': mobileNumber, 'deviceId': deviceId};
}
