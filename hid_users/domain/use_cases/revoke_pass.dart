import 'package:cds_web_app/clean/core/errors/failures.dart';
import 'package:cds_web_app/clean/core/use_case/use_case.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/repository/hid_users_repository.dart';
import 'package:fpdart/fpdart.dart';

class RevokePass implements UseCase<void, RevokePassParams> {
  final HidUsersRepository repository;

  RevokePass(this.repository);

  @override
  Future<Either<Failure, void>> call(RevokePassParams params) async {
    return await repository.revokePass(passId: params.passId);
  }
}

class RevokePassParams {
  final String passId;

  RevokePassParams({required this.passId});
}
