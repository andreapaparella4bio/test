import 'package:cds_web_app/clean/core/errors/failures.dart';
import 'package:cds_web_app/clean/core/use_case/use_case.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/repository/hid_users_repository.dart';
import 'package:fpdart/fpdart.dart';

class SearchUser implements UseCase<User, SearchUserParams> {
  final HidUsersRepository repository;

  SearchUser(this.repository);

  @override
  Future<Either<Failure, User>> call(SearchUserParams params) async {
    return await repository.getUserByUsername(username: params.username);
  }
}

class SearchUserParams {
  final String username;

  SearchUserParams({required this.username});
}
