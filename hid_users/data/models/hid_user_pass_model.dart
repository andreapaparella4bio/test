import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user_pass.dart';

class HidUserPassModel extends HidUserPass {
  HidUserPassModel({
    required super.passId,
    required super.deviceType,
    required super.platformType,
    required super.cardNumber,
    required super.keyset,
  });

  factory HidUserPassModel.fromJson(Map<String, dynamic> json) {
    return HidUserPassModel(
      passId: json['passId'] as String? ?? '',
      deviceType: json['deviceType'] as String? ?? '',
      platformType: json['platformType'] as String? ?? '',
      cardNumber: json['cardNumber'] as int? ?? 0,
      keyset: json['keyset'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'passId': passId,
      'deviceType': deviceType,
      'platformType': platformType,
      'cardNumber': cardNumber,
      'keyset': keyset,
    };
  }
}
