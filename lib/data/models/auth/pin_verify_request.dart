class PinVerifyRequest {
  final String pin;

  const PinVerifyRequest({required this.pin});

  Map<String, dynamic> toJson() => {'pin': pin};
}
