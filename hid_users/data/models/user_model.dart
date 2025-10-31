import 'package:cds_web_app/clean/features/hid_users/domain/entities/user.dart';

/// Data model for User from GET /users API
class UserModel extends User {
  UserModel({
    required super.id,
    required super.employeeId,
    required super.username,
    required super.firstName,
    required super.lastName,
    required super.fullName,
    required super.email,
    required super.company,
    required super.department,
    required super.businessUnit,
    required super.title,
    required super.location,
    required super.internal,
    super.accessGroup,
    super.photo,
    super.termsAndConditionsAccepted,
    super.qrCodeId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int? ?? 0,
      employeeId: json['employeeId'] as String? ?? '',
      username: json['username'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      company: json['company'] as String? ?? '',
      department: json['department'] as String? ?? '',
      businessUnit: json['businessUnit'] as String? ?? '',
      title: json['title'] as String? ?? '',
      location: json['location'] as String? ?? '',
      internal: json['internal'] as int? ?? 0,
      accessGroup: json['accessGroup'] as int?,
      photo: json['photo'] as String?,
      termsAndConditionsAccepted: json['termsAndConditionsAccepted'] as int?,
      qrCodeId: json['QRCodeId'] as int?,
    );
  }
}
