class FcmTokenRequest {
  final String fcmToken;

  const FcmTokenRequest(this.fcmToken);

  Map<String, dynamic> toJson() => {'fcmToken': fcmToken};
}
