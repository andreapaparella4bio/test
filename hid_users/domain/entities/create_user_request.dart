/// Request entity for creating a new HID user
///
/// This entity contains all the required and optional fields
/// needed to create a user in the HID Origo platform.
class CreateUserRequest {
  /// Unique external identifier for the user (used as externalId in HID)
  final String username;

  /// User's first name
  final String firstName;

  /// User's last name
  final String lastName;

  /// User's corporate email address
  final String email;

  /// Department or team to which the user belongs
  final String department;

  /// Business unit or organizational code
  final String businessUnit;

  /// User's job title or role
  final String title;

  /// Flag indicating whether the user is internal (1) or external (0)
  final int internal;

  /// Optional: File name of the user's photo in the S3 bucket
  /// If null, a default photo will be used
  final String? photo;

  CreateUserRequest({
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.department,
    required this.businessUnit,
    required this.title,
    required this.internal,
    this.photo,
  });
}
