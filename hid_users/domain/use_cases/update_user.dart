import 'package:cds_web_app/clean/core/errors/failures.dart';
import 'package:cds_web_app/clean/core/use_case/use_case.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/update_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/repository/hid_users_repository.dart';
import 'package:fpdart/fpdart.dart';

class UpdateUser implements UseCase<HidUser, UpdateUserParams> {
  final HidUsersRepository repository;

  UpdateUser(this.repository);

  @override
  Future<Either<Failure, HidUser>> call(UpdateUserParams params) async {
    return await repository.updateUser(request: params.request);
  }
}

class UpdateUserParams {
  final UpdateUserRequest request;

  UpdateUserParams({required this.request});
}
