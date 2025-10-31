import 'package:cds_web_app/clean/features/hid_users/data/models/hid_user_pass_model.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user_passes_response.dart';

class HidUserPassesResponseModel extends HidUserPassesResponse {
  HidUserPassesResponseModel({
    required super.userId,
    required super.totalItems,
    required super.passes,
  });

  factory HidUserPassesResponseModel.fromJson(Map<String, dynamic> json) {
    return HidUserPassesResponseModel(
      userId: json['userId'] as String? ?? '',
      totalItems: json['totalItems'] as int? ?? 0,
      passes: (json['passes'] as List<dynamic>?)
              ?.map((pass) => HidUserPassModel.fromJson(pass as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'totalItems': totalItems,
      'passes': passes.map((pass) => (pass as HidUserPassModel).toJson()).toList(),
    };
  }
}
