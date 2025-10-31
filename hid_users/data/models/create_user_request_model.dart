import 'package:cds_web_app/clean/features/hid_users/domain/entities/create_user_request.dart';

/// Data model for creating a new HID user
///
/// Extends [CreateUserRequest] entity and adds JSON serialization
class CreateUserRequestModel extends CreateUserRequest {
  CreateUserRequestModel({
    required super.username,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.department,
    required super.businessUnit,
    required super.title,
    required super.internal,
    super.photo,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'department': department,
      'businessUnit': businessUnit,
      'title': title,
      'internal': internal,
    };

    // Only include photo if provided
    if (photo != null && photo!.isNotEmpty) {
      json['photo'] = photo;
    }

    return json;
  }
}
