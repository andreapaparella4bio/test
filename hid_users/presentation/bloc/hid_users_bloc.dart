import 'package:cds_web_app/clean/features/hid_users/domain/entities/create_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_users_response.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/update_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/use_cases/create_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/use_cases/delete_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/use_cases/get_all_users.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/use_cases/revoke_pass.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/use_cases/search_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/use_cases/update_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'hid_users_event.dart';
part 'hid_users_state.dart';

class HidUsersBloc extends Bloc<HidUsersEvent, HidUsersState> {
  final GetAllUsers _getAllUsers;
  final UpdateUser _updateUser;
  final DeleteUser _deleteUser;
  final CreateUser _createUser;
  final SearchUser _searchUser;
  final RevokePass _revokePass;
  int _currentPageSize = 20;
  int _currentStartIndex = 0;

  HidUsersBloc({
    required GetAllUsers getAllUsers,
    required UpdateUser updateUser,
    required DeleteUser deleteUser,
    required CreateUser createUser,
    required SearchUser searchUser,
    required RevokePass revokePass,
  })  : _getAllUsers = getAllUsers,
        _updateUser = updateUser,
        _deleteUser = deleteUser,
        _createUser = createUser,
        _searchUser = searchUser,
        _revokePass = revokePass,
        super(HidUsersInitial()) {
    on<FetchAllUsers>(_onFetchAllUsers);
    on<ChangePage>(_onChangePage);
    on<ChangePageSize>(_onChangePageSize);
    on<RefreshUsers>(_onRefreshUsers);
    on<UpdateUserEvent>(_onUpdateUser);
    on<DeleteUserEvent>(_onDeleteUser);
    on<CreateUserEvent>(_onCreateUser);
    on<SearchUserEvent>(_onSearchUser);
    on<RevokePassEvent>(_onRevokePass);
  }

  void _onFetchAllUsers(
    FetchAllUsers event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Fetching users with startIndex=${event.startIndex}, count=${event.count}');
    emit(HidUsersLoading());

    _currentStartIndex = event.startIndex;
    _currentPageSize = event.count;

    final result = await _getAllUsers(
      GetAllUsersParams(
        startIndex: event.startIndex,
        count: event.count,
      ),
    );

    result.fold(
      (failure) {
        print('[HidUsersBloc] Fetch users FAILED: ${failure.message}');
        emit(HidUsersError(failure.message));
      },
      (response) {
        print('[HidUsersBloc] Fetch users SUCCESS');
        print('[HidUsersBloc] Total results: ${response.totalResults}');
        print('[HidUsersBloc] Items per page: ${response.itemsPerPage}');
        print('[HidUsersBloc] Users count: ${response.resources.length}');
        emit(HidUsersLoaded(
          response: response,
          currentPageSize: _currentPageSize,
        ));
      },
    );
  }

  void _onChangePage(
    ChangePage event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Changing to page ${event.pageNumber}');

    final newStartIndex = (event.pageNumber - 1) * _currentPageSize;

    add(FetchAllUsers(
      startIndex: newStartIndex,
      count: _currentPageSize,
    ));
  }

  void _onChangePageSize(
    ChangePageSize event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Changing page size to ${event.pageSize}');

    _currentPageSize = event.pageSize;

    add(FetchAllUsers(
      startIndex: 0,
      count: event.pageSize,
    ));
  }

  void _onRefreshUsers(
    RefreshUsers event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Refreshing users');

    add(FetchAllUsers(
      startIndex: _currentStartIndex,
      count: _currentPageSize,
    ));
  }

  void _onUpdateUser(
    UpdateUserEvent event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Updating user: ${event.request.userId}');
    emit(UserUpdateInProgress());

    final result = await _updateUser(
      UpdateUserParams(request: event.request),
    );

    result.fold(
      (failure) {
        print('[HidUsersBloc] Update user FAILED: ${failure.message}');
        emit(UserUpdateError(failure.message));
      },
      (updatedUser) {
        print('[HidUsersBloc] Update user SUCCESS');
        emit(UserUpdateSuccess(updatedUser));
      },
    );
  }

  void _onDeleteUser(
    DeleteUserEvent event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Deleting user: ${event.userId}');
    emit(UserDeleteInProgress());

    final result = await _deleteUser(
      DeleteUserParams(userId: event.userId),
    );

    result.fold(
      (failure) {
        print('[HidUsersBloc] Delete user FAILED: ${failure.message}');
        emit(UserDeleteError(failure.message));
      },
      (_) {
        print('[HidUsersBloc] Delete user SUCCESS');
        emit(UserDeleteSuccess(event.userId));
      },
    );
  }

  void _onCreateUser(
    CreateUserEvent event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Creating user: ${event.request.username}');
    emit(UserCreateInProgress());

    final result = await _createUser(
      CreateUserParams(request: event.request),
    );

    result.fold(
      (failure) {
        print('[HidUsersBloc] Create user FAILED: ${failure.message}');
        emit(UserCreateError(failure.message));
      },
      (createdUser) {
        print('[HidUsersBloc] Create user SUCCESS: ${createdUser.id}');
        emit(UserCreateSuccess(createdUser));
      },
    );
  }

  void _onSearchUser(
    SearchUserEvent event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Searching user: ${event.username}');
    emit(UserSearchInProgress());

    final result = await _searchUser(
      SearchUserParams(username: event.username),
    );

    result.fold(
      (failure) {
        print('[HidUsersBloc] Search user FAILED: ${failure.message}');
        emit(UserSearchError(failure.message));
      },
      (user) {
        print('[HidUsersBloc] Search user SUCCESS: ${user.fullName}');
        emit(UserSearchSuccess(user));
      },
    );
  }

  void _onRevokePass(
    RevokePassEvent event,
    Emitter<HidUsersState> emit,
  ) async {
    print('[HidUsersBloc] Revoking pass: ${event.passId}');
    emit(PassRevokeInProgress());

    final result = await _revokePass(
      RevokePassParams(passId: event.passId),
    );

    result.fold(
      (failure) {
        print('[HidUsersBloc] Revoke pass FAILED: ${failure.message}');
        emit(PassRevokeError(failure.message));
      },
      (_) {
        print('[HidUsersBloc] Revoke pass SUCCESS');
        emit(PassRevokeSuccess(event.passId));
      },
    );
  }
}
