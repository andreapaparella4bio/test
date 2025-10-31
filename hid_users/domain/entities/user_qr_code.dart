class UserQRCode {
  final int id;
  final String qrCode;
  final DateTime expirationDate;
  final DateTime startDate;
  final String assigner;
  final String assignedUser;
  final DateTime timestamp;

  UserQRCode({
    required this.id,
    required this.qrCode,
    required this.expirationDate,
    required this.startDate,
    required this.assigner,
    required this.assignedUser,
    required this.timestamp,
  });

  bool get isExpired => DateTime.now().isAfter(expirationDate);
  bool get isActive =>
      DateTime.now().isAfter(startDate) &&
      DateTime.now().isBefore(expirationDate);
  bool get isPending => DateTime.now().isBefore(startDate);
}
