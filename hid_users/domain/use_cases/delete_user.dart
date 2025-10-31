import 'package:cds_web_app/clean/core/errors/failures.dart';
import 'package:cds_web_app/clean/core/use_case/use_case.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/repository/hid_users_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteUser implements UseCase<void, DeleteUserParams> {
  final HidUsersRepository repository;

  DeleteUser(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteUserParams params) async {
    return await repository.deleteUser(userId: params.userId);
  }
}

class DeleteUserParams {
  final String userId;

  DeleteUserParams({required this.userId});
}
