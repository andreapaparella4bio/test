import 'package:cds_web_app/clean/features/hid_users/domain/entities/user_qr_code.dart';

class UserQRCodeModel extends UserQRCode {
  UserQRCodeModel({
    required super.id,
    required super.qrCode,
    required super.expirationDate,
    required super.startDate,
    required super.assigner,
    required super.assignedUser,
    required super.timestamp,
  });

  factory UserQRCodeModel.fromJson(Map<String, dynamic> json) {
    final qrCodeData = json['qrCode'] as Map<String, dynamic>;

    return UserQRCodeModel(
      id: qrCodeData['id'] as int,
      qrCode: qrCodeData['QRCode'] as String,
      expirationDate: DateTime.parse(qrCodeData['expirationDate'] as String),
      startDate: DateTime.parse(qrCodeData['startDate'] as String),
      assigner: qrCodeData['assigner'] as String,
      assignedUser: qrCodeData['assignedUser'] as String,
      timestamp: DateTime.parse(qrCodeData['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'qrCode': {
        'id': id,
        'QRCode': qrCode,
        'expirationDate': expirationDate.toIso8601String(),
        'startDate': startDate.toIso8601String(),
        'assigner': assigner,
        'assignedUser': assignedUser,
        'timestamp': timestamp.toIso8601String(),
      }
    };
  }
}
