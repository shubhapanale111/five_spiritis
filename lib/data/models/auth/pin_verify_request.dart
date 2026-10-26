class PinVerifyRequest {
  final String pin;
  final Map<String, dynamic> deviceInfo;

  const PinVerifyRequest({required this.pin, this.deviceInfo = const {}});

  Map<String, dynamic> toJson() => {
    'pin': pin,
    ...deviceInfo,
  };
}
