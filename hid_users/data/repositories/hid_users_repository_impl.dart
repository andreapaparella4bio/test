import 'package:cds_web_app/clean/core/errors/exceptions.dart';
import 'package:cds_web_app/clean/core/errors/failures.dart';
import 'package:cds_web_app/clean/features/hid_users/data/data_sources/hid_users_data_source.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/create_user_request_model.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/hid_user_model.dart';
import 'package:cds_web_app/clean/features/hid_users/data/models/update_user_request_model.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/create_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_users_response.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/update_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/repository/hid_users_repository.dart';
import 'package:fpdart/fpdart.dart';

class HidUsersRepositoryImpl implements HidUsersRepository {
  final HidUsersDataSource dataSource;

  HidUsersRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, HidUsersResponse>> fetchAllUsers({
    required int startIndex,
    required int count,
  }) async {
    try {
      final response = await dataSource.fetchAllUsers(
        startIndex: startIndex,
        count: count,
      );
      return right(response);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, HidUser>> updateUser({
    required UpdateUserRequest request,
  }) async {
    try {
      final requestModel = UpdateUserRequestModel(
        userId: request.userId,
        username: request.username,
        firstName: request.firstName,
        lastName: request.lastName,
        email: request.email,
        department: request.department,
        businessUnit: request.businessUnit,
        title: request.title,
        internal: request.internal,
      );

      final updatedUser = await dataSource.updateUser(request: requestModel);
      return right(updatedUser);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUser({
    required String userId,
  }) async {
    try {
      await dataSource.deleteUser(userId: userId);
      return right(null);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, HidUser>> createUser({
    required CreateUserRequest request,
  }) async {
    try {
      final requestModel = CreateUserRequestModel(
        username: request.username,
        firstName: request.firstName,
        lastName: request.lastName,
        email: request.email,
        department: request.department,
        businessUnit: request.businessUnit,
        title: request.title,
        internal: request.internal,
        photo: request.photo,
      );

      final createdUser = await dataSource.createUser(request: requestModel);
      return right(createdUser);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> getUserByUsername({
    required String username,
  }) async {
    try {
      final user = await dataSource.getUserByUsername(username: username);
      return right(user);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> revokePass({
    required String passId,
  }) async {
    try {
      await dataSource.revokePass(passId: passId);
      return right(null);
    } on ServerException catch (e) {
      return left(Failure(e.message));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
