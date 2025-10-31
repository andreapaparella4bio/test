part of 'hid_users_bloc.dart';

@immutable
sealed class HidUsersState {}

final class HidUsersInitial extends HidUsersState {}

final class HidUsersLoading extends HidUsersState {}

final class HidUsersLoaded extends HidUsersState {
  final HidUsersResponse response;
  final int currentPageSize;

  HidUsersLoaded({
    required this.response,
    required this.currentPageSize,
  });
}

final class HidUsersError extends HidUsersState {
  final String message;

  HidUsersError(this.message);
}

final class UserUpdateInProgress extends HidUsersState {}

final class UserUpdateSuccess extends HidUsersState {
  final HidUser updatedUser;

  UserUpdateSuccess(this.updatedUser);
}

final class UserUpdateError extends HidUsersState {
  final String message;

  UserUpdateError(this.message);
}

final class UserDeleteInProgress extends HidUsersState {}

final class UserDeleteSuccess extends HidUsersState {
  final String userId;

  UserDeleteSuccess(this.userId);
}

final class UserDeleteError extends HidUsersState {
  final String message;

  UserDeleteError(this.message);
}

final class UserCreateInProgress extends HidUsersState {}

final class UserCreateSuccess extends HidUsersState {
  final HidUser createdUser;

  UserCreateSuccess(this.createdUser);
}

final class UserCreateError extends HidUsersState {
  final String message;

  UserCreateError(this.message);
}

final class UserSearchInProgress extends HidUsersState {}

final class UserSearchSuccess extends HidUsersState {
  final User user;

  UserSearchSuccess(this.user);
}

final class UserSearchError extends HidUsersState {
  final String message;

  UserSearchError(this.message);
}

final class PassRevokeInProgress extends HidUsersState {}

final class PassRevokeSuccess extends HidUsersState {
  final String passId;

  PassRevokeSuccess(this.passId);
}

final class PassRevokeError extends HidUsersState {
  final String message;

  PassRevokeError(this.message);
}
