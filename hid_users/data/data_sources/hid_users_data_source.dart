import 'dart:convert';
import 'package:cds_web_app/clean/core/errors/exceptions.dart';
import 'package:cds_web_app/clean/core/utils/custom_http.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/create_user_request_model.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/hid_user_model.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/hid_users_response_model.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/hid_user_passes_response_model.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/update_user_request_model.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/user_model.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/user_qr_code_model.dart';

abstract interface class HidUsersDataSource {
  Future<HidUsersResponseModel> fetchAllUsers({
    required int startIndex,
    required int count,
  });

  Future<HidUserModel> updateUser({
    required UpdateUserRequestModel request,
  });

  Future<void> deleteUser({
    required String userId,
  });

  Future<HidUserPassesResponseModel> getUserPasses({
    required String userId,
    String? status,
  });

  Future<HidUserModel> createUser({
    required CreateUserRequestModel request,
  });

  Future<UserModel> getUserByUsername({
    required String username,
  });

  Future<void> revokePass({
    required String passId,
  });

  Future<UserQRCodeModel?> getQRCodeByUsername({
    required String username,
  });
}

class HidUsersDataSourceImpl implements HidUsersDataSource {
  HidUsersDataSourceImpl();

  @override
  Future<HidUsersResponseModel> fetchAllUsers({
    required int startIndex,
    required int count,
  }) async {
    print('[HidUsersDataSource] Starting HTTP request');
    print('[HidUsersDataSource] Endpoint: /Prod/hid-users');
    print('[HidUsersDataSource] Query params: startIndex=$startIndex, count=$count');

    try {
      final response = await customGet(
        '/Prod/hid-users',
        queryParameters: {
          'startIndex': startIndex.toString(),
          'count': count.toString(),
        },
      );

      print('[HidUsersDataSource] Response status code: ${response.statusCode}');
      print('[HidUsersDataSource] Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseBody = jsonDecode(response.body);
        print('[HidUsersDataSource] Decoded response: $responseBody');

        final hidUsersResponse = HidUsersResponseModel.fromJson(responseBody);
        print('[HidUsersDataSource] HidUsersResponse parsed successfully');
        print('[HidUsersDataSource] Total results: ${hidUsersResponse.totalResults}');
        print('[HidUsersDataSource] Items per page: ${hidUsersResponse.itemsPerPage}');
        print('[HidUsersDataSource] Resources count: ${hidUsersResponse.resources.length}');

        return hidUsersResponse;
      } else if (response.statusCode == 400) {
        print('[HidUsersDataSource] Bad request: ${response.body}');
        throw ServerException('Invalid parameters: startIndex and count must be numbers');
      } else if (response.statusCode == 500) {
        print('[HidUsersDataSource] Server error: ${response.body}');
        throw ServerException('Internal server error occurred');
      } else {
        print('[HidUsersDataSource] Unexpected status code: ${response.statusCode}');
        throw ServerException('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[HidUsersDataSource] Exception during HTTP request: $e');
      print('[HidUsersDataSource] Exception type: ${e.runtimeType}');
      rethrow;
    }
  }

  @override
  Future<HidUserModel> updateUser({
    required UpdateUserRequestModel request,
  }) async {
    print('[HidUsersDataSource] Starting update user HTTP request');
    print('[HidUsersDataSource] Endpoint: /Prod/hid-user/${request.userId}');
    print('[HidUsersDataSource] Request data: ${request.toJson()}');

    try {
      final response = await customPut(
        '/Prod/hid-user/${request.userId}',
        body: jsonEncode(request.toJson()),
      );

      print('[HidUsersDataSource] Response status code: ${response.statusCode}');
      print('[HidUsersDataSource] Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseBody = jsonDecode(response.body);
        print('[HidUsersDataSource] User updated successfully');

        // Response includes hidResponse object
        if (responseBody['hidResponse'] != null) {
          return HidUserModel.fromJson(responseBody['hidResponse']);
        } else {
          // Fallback if response structure is different
          return HidUserModel.fromJson(responseBody);
        }
      } else if (response.statusCode == 400) {
        print('[HidUsersDataSource] Bad request: ${response.body}');
        throw ServerException('Invalid user data provided');
      } else if (response.statusCode == 404) {
        print('[HidUsersDataSource] User not found: ${response.body}');
        throw ServerException('User not found');
      } else if (response.statusCode == 500) {
        print('[HidUsersDataSource] Server error: ${response.body}');
        throw ServerException('Internal server error occurred');
      } else {
        print('[HidUsersDataSource] Unexpected status code: ${response.statusCode}');
        throw ServerException('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[HidUsersDataSource] Exception during update user request: $e');
      print('[HidUsersDataSource] Exception type: ${e.runtimeType}');
      rethrow;
    }
  }

  @override
  Future<void> deleteUser({
    required String userId,
  }) async {
    print('[HidUsersDataSource] Starting delete user HTTP request');
    print('[HidUsersDataSource] Endpoint: /Prod/hid-user/$userId');

    try {
      final response = await customDelete('/Prod/hid-user/$userId');

      print('[HidUsersDataSource] Response status code: ${response.statusCode}');
      print('[HidUsersDataSource] Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        print('[HidUsersDataSource] User deleted successfully');
        return;
      } else if (response.statusCode == 400) {
        print('[HidUsersDataSource] Bad request: ${response.body}');
        throw ServerException('Missing userId parameter');
      } else if (response.statusCode == 404) {
        print('[HidUsersDataSource] User not found: ${response.body}');
        throw ServerException('User does not exist');
      } else if (response.statusCode == 502) {
        print('[HidUsersDataSource] Bad gateway: ${response.body}');
        throw ServerException('HID or Digitronica operation failed');
      } else if (response.statusCode == 500) {
        print('[HidUsersDataSource] Server error: ${response.body}');
        throw ServerException('Internal server error occurred');
      } else {
        print('[HidUsersDataSource] Unexpected status code: ${response.statusCode}');
        throw ServerException('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[HidUsersDataSource] Exception during delete user request: $e');
      print('[HidUsersDataSource] Exception type: ${e.runtimeType}');
      rethrow;
    }
  }

  @override
  Future<HidUserPassesResponseModel> getUserPasses({
    required String userId,
    String? status,
  }) async {
    print('[HidUsersDataSource] Starting get user passes HTTP request');
    print('[HidUsersDataSource] Endpoint: /Prod/hid-user-passes/$userId');
    print('[HidUsersDataSource] Status filter: $status');

    try {
      final queryParameters = <String, String>{};
      if (status != null && status.isNotEmpty) {
        queryParameters['status'] = status;
      }

      final response = await customGet(
        '/Prod/hid-user-passes/$userId',
        queryParameters: queryParameters.isNotEmpty ? queryParameters : null,
      );

      print('[HidUsersDataSource] Response status code: ${response.statusCode}');
      print('[HidUsersDataSource] Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseBody = jsonDecode(response.body);
        print('[HidUsersDataSource] Decoded response: $responseBody');

        final passesResponse = HidUserPassesResponseModel.fromJson(responseBody);
        print('[HidUsersDataSource] Passes response parsed successfully');
        print('[HidUsersDataSource] Total passes: ${passesResponse.totalItems}');

        return passesResponse;
      } else if (response.statusCode == 400) {
        print('[HidUsersDataSource] Bad request: ${response.body}');
        throw ServerException('Missing or invalid user_id parameter');
      } else if (response.statusCode == 500) {
        print('[HidUsersDataSource] Server error: ${response.body}');
        throw ServerException('Internal server error occurred');
      } else {
        print('[HidUsersDataSource] Unexpected status code: ${response.statusCode}');
        throw ServerException('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[HidUsersDataSource] Exception during get user passes request: $e');
      print('[HidUsersDataSource] Exception type: ${e.runtimeType}');
      rethrow;
    }
  }

  @override
  Future<HidUserModel> createUser({
    required CreateUserRequestModel request,
  }) async {
    print('[HidUsersDataSource] Starting create user HTTP request');
    print('[HidUsersDataSource] Endpoint: /Prod/hid-user');
    print('[HidUsersDataSource] User data: ${request.toJson()}');

    try {
      final response = await customPost(
        '/Prod/hid-user',
        body: jsonEncode(request.toJson()),
      );

      print('[HidUsersDataSource] Response status code: ${response.statusCode}');
      print('[HidUsersDataSource] Response body: ${response.body}');

      if (response.statusCode == 201) {
        final responseBody = jsonDecode(response.body);
        print('[HidUsersDataSource] User created successfully');

        // API returns { message, hidResponse } - need to extract hidResponse
        final hidResponse = responseBody['hidResponse'] ?? responseBody;
        return HidUserModel.fromJson(hidResponse);
      } else if (response.statusCode == 400) {
        print('[HidUsersDataSource] Bad request: ${response.body}');
        throw ServerException('Missing or invalid required fields');
      } else if (response.statusCode == 409) {
        print('[HidUsersDataSource] Conflict: ${response.body}');
        throw ServerException('Username already exists');
      } else if (response.statusCode == 502) {
        print('[HidUsersDataSource] Bad gateway: ${response.body}');
        throw ServerException('HID system error occurred');
      } else if (response.statusCode == 500) {
        print('[HidUsersDataSource] Server error: ${response.body}');
        throw ServerException('Internal server error occurred');
      } else {
        print('[HidUsersDataSource] Unexpected status code: ${response.statusCode}');
        throw ServerException('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[HidUsersDataSource] Exception during create user request: $e');
      print('[HidUsersDataSource] Exception type: ${e.runtimeType}');
      rethrow;
    }
  }

  @override
  Future<UserModel> getUserByUsername({
    required String username,
  }) async {
    print('[HidUsersDataSource] Starting get user by username HTTP request');
    print('[HidUsersDataSource] Endpoint: /Prod/users?username=$username');

    try {
      final response = await customGet(
        '/Prod/users',
        queryParameters: {'username': username},
      );

      print('[HidUsersDataSource] Response status code: ${response.statusCode}');
      print('[HidUsersDataSource] Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseBody = jsonDecode(response.body);
        print('[HidUsersDataSource] Decoded response: $responseBody');

        // API returns { limit, offset, results: [...] }
        final results = responseBody['results'] as List<dynamic>?;

        if (results == null || results.isEmpty) {
          print('[HidUsersDataSource] No user found with username: $username');
          throw ServerException('User not found');
        }

        // Take the first result
        final userJson = results.first as Map<String, dynamic>;
        final user = UserModel.fromJson(userJson);
        print('[HidUsersDataSource] User found: ${user.fullName}');

        return user;
      } else if (response.statusCode == 404) {
        print('[HidUsersDataSource] User not found: ${response.body}');
        throw ServerException('User not found');
      } else if (response.statusCode == 400) {
        print('[HidUsersDataSource] Bad request: ${response.body}');
        throw ServerException('Invalid query parameters');
      } else if (response.statusCode == 500) {
        print('[HidUsersDataSource] Server error: ${response.body}');
        throw ServerException('Internal server error occurred');
      } else {
        print('[HidUsersDataSource] Unexpected status code: ${response.statusCode}');
        throw ServerException('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[HidUsersDataSource] Exception during get user by username request: $e');
      print('[HidUsersDataSource] Exception type: ${e.runtimeType}');
      rethrow;
    }
  }

  @override
  Future<void> revokePass({
    required String passId,
  }) async {
    print('[HidUsersDataSource] Starting revoke pass HTTP request');
    print('[HidUsersDataSource] Endpoint: /Prod/hid-pass/$passId');

    try {
      final response = await customDelete('/Prod/hid-pass/$passId');

      print('[HidUsersDataSource] Response status code: ${response.statusCode}');
      print('[HidUsersDataSource] Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        print('[HidUsersDataSource] Pass revoked successfully');
        return;
      } else if (response.statusCode == 400) {
        print('[HidUsersDataSource] Bad request: ${response.body}');
        throw ServerException('Missing or invalid passId parameter');
      } else if (response.statusCode == 404) {
        print('[HidUsersDataSource] Pass not found: ${response.body}');
        throw ServerException('Pass does not exist');
      } else if (response.statusCode == 502) {
        print('[HidUsersDataSource] Bad gateway: ${response.body}');
        throw ServerException('HID or Digitronica operation failed');
      } else if (response.statusCode == 500) {
        print('[HidUsersDataSource] Server error: ${response.body}');
        throw ServerException('Internal server error occurred');
      } else {
        print('[HidUsersDataSource] Unexpected status code: ${response.statusCode}');
        throw ServerException('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[HidUsersDataSource] Exception during revoke pass request: $e');
      print('[HidUsersDataSource] Exception type: ${e.runtimeType}');
      rethrow;
    }
  }

  @override
  Future<UserQRCodeModel?> getQRCodeByUsername({
    required String username,
  }) async {
    print('[HidUsersDataSource] Starting get QR code by username HTTP request');
    print('[HidUsersDataSource] Endpoint: /Prod/qr-code?username=$username');

    try {
      final response = await customGet(
        '/Prod/qr-code',
        queryParameters: {'username': username},
      );

      print('[HidUsersDataSource] Response status code: ${response.statusCode}');
      print('[HidUsersDataSource] Response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseBody = jsonDecode(response.body);
        print('[HidUsersDataSource] QR code retrieved successfully');

        return UserQRCodeModel.fromJson(responseBody);
      } else if (response.statusCode == 404) {
        print('[HidUsersDataSource] QR code not found for user: $username');
        return null;
      } else if (response.statusCode == 400) {
        print('[HidUsersDataSource] Bad request: ${response.body}');
        throw ServerException('Invalid username parameter');
      } else if (response.statusCode == 500) {
        print('[HidUsersDataSource] Server error: ${response.body}');
        throw ServerException('Internal server error occurred');
      } else {
        print('[HidUsersDataSource] Unexpected status code: ${response.statusCode}');
        throw ServerException('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('[HidUsersDataSource] Exception during get QR code request: $e');
      print('[HidUsersDataSource] Exception type: ${e.runtimeType}');
      rethrow;
    }
  }
}
