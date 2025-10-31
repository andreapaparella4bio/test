/// Request entity for updating a HID user
///
/// This represents the data required to update an existing user
/// in the HID Origo system via PUT /hid-user/{userId}
class UpdateUserRequest {
  final String userId; // HID user ID (UUID)
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String department;
  final String businessUnit;
  final String title;
  final int internal; // 1 = Employee, 0 = Contractor

  UpdateUserRequest({
    required this.userId,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.department,
    required this.businessUnit,
    required this.title,
    required this.internal,
  });
}
