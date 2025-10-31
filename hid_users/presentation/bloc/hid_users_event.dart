part of 'hid_users_bloc.dart';

@immutable
sealed class HidUsersEvent {}

final class FetchAllUsers extends HidUsersEvent {
  final int startIndex;
  final int count;

  FetchAllUsers({
    this.startIndex = 0,
    this.count = 20,
  });
}

final class ChangePage extends HidUsersEvent {
  final int pageNumber;

  ChangePage(this.pageNumber);
}

final class ChangePageSize extends HidUsersEvent {
  final int pageSize;

  ChangePageSize(this.pageSize);
}

final class RefreshUsers extends HidUsersEvent {}

final class UpdateUserEvent extends HidUsersEvent {
  final UpdateUserRequest request;

  UpdateUserEvent(this.request);
}

final class DeleteUserEvent extends HidUsersEvent {
  final String userId;

  DeleteUserEvent(this.userId);
}

final class CreateUserEvent extends HidUsersEvent {
  final CreateUserRequest request;

  CreateUserEvent(this.request);
}

final class SearchUserEvent extends HidUsersEvent {
  final String username;

  SearchUserEvent(this.username);
}

final class RevokePassEvent extends HidUsersEvent {
  final String passId;

  RevokePassEvent(this.passId);
}
