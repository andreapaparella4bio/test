import 'package:cds_web_app/clean/core/errors/failures.dart';
import 'package:cds_web_app/clean/core/use_case/use_case.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/create_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/repository/hid_users_repository.dart';
import 'package:fpdart/fpdart.dart';

class CreateUser implements UseCase<HidUser, CreateUserParams> {
  final HidUsersRepository repository;

  CreateUser(this.repository);

  @override
  Future<Either<Failure, HidUser>> call(CreateUserParams params) async {
    return await repository.createUser(request: params.request);
  }
}

class CreateUserParams {
  final CreateUserRequest request;

  CreateUserParams({required this.request});
}
