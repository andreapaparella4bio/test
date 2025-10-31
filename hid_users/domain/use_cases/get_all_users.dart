import 'package:cds_web_app/clean/core/errors/failures.dart';
import 'package:cds_web_app/clean/core/use_case/use_case.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_users_response.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/repository/hid_users_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetAllUsers implements UseCase<HidUsersResponse, GetAllUsersParams> {
  final HidUsersRepository repository;

  GetAllUsers(this.repository);

  @override
  Future<Either<Failure, HidUsersResponse>> call(GetAllUsersParams params) async {
    return await repository.fetchAllUsers(
      startIndex: params.startIndex,
      count: params.count,
    );
  }
}

class GetAllUsersParams {
  final int startIndex;
  final int count;

  GetAllUsersParams({
    this.startIndex = 0,
    this.count = 20,
  });
}
