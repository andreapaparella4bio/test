class HidUserPass {
  final String passId;
  final String deviceType; // PHONE or WATCH
  final String platformType; // APPLE_WALLET or GOOGLE_WALLET
  final int cardNumber;
  final String keyset;

  HidUserPass({
    required this.passId,
    required this.deviceType,
    required this.platformType,
    required this.cardNumber,
    required this.keyset,
  });
}
