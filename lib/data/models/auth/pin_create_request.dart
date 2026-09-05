class PinCreateRequest {
  final String pin;

  const PinCreateRequest({required this.pin});

  Map<String, dynamic> toJson() => {'pin': pin};
}
