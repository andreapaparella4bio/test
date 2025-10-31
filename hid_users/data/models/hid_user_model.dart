import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';

class HidUserModel extends HidUser {
  HidUserModel({
    required super.id,
    required super.userName,
    required super.displayName,
    required super.active,
    required super.email,
    required super.userType,
    required super.role,
    required super.department,
    required super.organization,
  });

  factory HidUserModel.fromJson(Map<String, dynamic> json) {
    return HidUserModel(
      id: json['id'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      active: json['active'] as bool? ?? false,
      email: json['email'] as String? ?? '',
      userType: json['userType'] as String? ?? '',
      role: json['role'] as String? ?? '',
      department: json['department'] as String? ?? '',
      organization: json['organization'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
      'displayName': displayName,
      'active': active,
      'email': email,
      'userType': userType,
      'role': role,
      'department': department,
      'organization': organization,
    };
  }
}
