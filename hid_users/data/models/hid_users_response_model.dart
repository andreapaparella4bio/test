import 'package:cds_web_app/clean/features/hid_users/data/models/hid_user_model.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_users_response.dart';

class HidUsersResponseModel extends HidUsersResponse {
  HidUsersResponseModel({
    required super.totalResults,
    required super.itemsPerPage,
    required super.startIndex,
    required super.resources,
  });

  factory HidUsersResponseModel.fromJson(Map<String, dynamic> json) {
    final resources = (json['Resources'] as List<dynamic>?)
            ?.map((user) => HidUserModel.fromJson(user as Map<String, dynamic>))
            .toList() ??
        [];

    return HidUsersResponseModel(
      totalResults: json['totalResults'] as int? ?? 0,
      itemsPerPage: json['itemsPerPage'] as int? ?? 0,
      startIndex: json['startIndex'] as int? ?? 0,
      resources: resources,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalResults': totalResults,
      'itemsPerPage': itemsPerPage,
      'startIndex': startIndex,
      'Resources': resources
          .map((user) => (user as HidUserModel).toJson())
          .toList(),
    };
  }
}
