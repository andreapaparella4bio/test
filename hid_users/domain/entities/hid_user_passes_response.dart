import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user_pass.dart';

class HidUserPassesResponse {
  final String userId;
  final int totalItems;
  final List<HidUserPass> passes;

  HidUserPassesResponse({
    required this.userId,
    required this.totalItems,
    required this.passes,
  });
}
