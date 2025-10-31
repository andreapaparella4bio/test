import 'package:cds_web_app/clean/features/hid_users/domain/entities/update_user_request.dart';

class UpdateUserRequestModel extends UpdateUserRequest {
  UpdateUserRequestModel({
    required super.userId,
    required super.username,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.department,
    required super.businessUnit,
    required super.title,
    required super.internal,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'department': department,
      'businessUnit': businessUnit,
      'title': title,
      'internal': internal,
    };
  }

  /// Create from domain entity
  factory UpdateUserRequestModel.fromEntity(UpdateUserRequest request) {
    return UpdateUserRequestModel(
      userId: request.userId,
      username: request.username,
      firstName: request.firstName,
      lastName: request.lastName,
      email: request.email,
      department: request.department,
      businessUnit: request.businessUnit,
      title: request.title,
      internal: request.internal,
    );
  }
}
