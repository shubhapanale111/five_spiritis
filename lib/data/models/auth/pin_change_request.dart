class PinChangeRequest {
  final String currentPin;
  final String newPin;

  const PinChangeRequest({required this.currentPin, required this.newPin});

  Map<String, dynamic> toJson() => {'currentPin': currentPin, 'newPin': newPin};
}
