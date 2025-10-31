import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';

class HidUsersResponse {
  final int totalResults;
  final int itemsPerPage;
  final int startIndex;
  final List<HidUser> resources;

  HidUsersResponse({
    required this.totalResults,
    required this.itemsPerPage,
    required this.startIndex,
    required this.resources,
  });

  int get totalPages => (totalResults / itemsPerPage).ceil();
  int get currentPage => (startIndex / itemsPerPage).floor() + 1;
  bool get hasNextPage => startIndex + itemsPerPage < totalResults;
  bool get hasPreviousPage => startIndex > 0;
}
