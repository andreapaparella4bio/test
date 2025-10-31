import 'package:cds_web_app/clean/core/errors/failures.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/create_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_users_response.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/update_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class HidUsersRepository {
  Future<Either<Failure, HidUsersResponse>> fetchAllUsers({
    required int startIndex,
    required int count,
  });

  Future<Either<Failure, HidUser>> updateUser({
    required UpdateUserRequest request,
  });

  Future<Either<Failure, void>> deleteUser({
    required String userId,
  });

  Future<Either<Failure, HidUser>> createUser({
    required CreateUserRequest request,
  });

  Future<Either<Failure, User>> getUserByUsername({
    required String username,
  });

  Future<Either<Failure, void>> revokePass({
    required String passId,
  });
}
