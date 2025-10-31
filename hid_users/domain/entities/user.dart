/// User entity from GET /users API (Digitronica system)
///
/// This represents a user in the company's main user management system,
/// NOT the HID Origo system. This is used to search for existing users
/// before creating them in HID.
class User {
  final int id;
  final String employeeId;
  final String username;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String company;
  final String department;
  final String businessUnit;
  final String title;
  final String location;
  final int internal; // 1 = internal, 0 = external
  final int? accessGroup;
  final String? photo;
  final int? termsAndConditionsAccepted;
  final int? qrCodeId;

  User({
    required this.id,
    required this.employeeId,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.company,
    required this.department,
    required this.businessUnit,
    required this.title,
    required this.location,
    required this.internal,
    this.accessGroup,
    this.photo,
    this.termsAndConditionsAccepted,
    this.qrCodeId,
  });
}
