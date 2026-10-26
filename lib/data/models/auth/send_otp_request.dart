class SendOtpRequest {
  final String mobileNumber;
  final String deviceId;
  // Device metadata collected by DeviceDescriptor; empty map means the reader
  // wasn't available (test / unsupported platform) and we send the legacy body.
  final Map<String, dynamic> deviceInfo;

  const SendOtpRequest({
    required this.mobileNumber,
    required this.deviceId,
    this.deviceInfo = const {},
  });

  Map<String, dynamic> toJson() => {
    'mobileNumber': mobileNumber,
    'deviceId': deviceId,
    ...deviceInfo,
  };
}
