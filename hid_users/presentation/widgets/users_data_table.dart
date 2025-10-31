import 'package:cds_web_app/clean/core/common/widgets/ui/badge.dart' as ui;
import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/app_text_styles.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/bloc/hid_users_bloc.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/user_detail_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UsersDataTable extends StatefulWidget {
  final List<HidUser> users;

  const UsersDataTable({
    super.key,
    required this.users,
  });

  @override
  State<UsersDataTable> createState() => _UsersDataTableState();
}

class _UsersDataTableState extends State<UsersDataTable> {
  String? _hoveredUserId;
  String? _hoveredDeleteUserId;
  String? _selectedUserId;
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Palette.surfaceLight,
        borderRadius: AppSpacing.borderRadiusMD,
        border: Border.all(color: Palette.grey300, width: 1),
      ),
      child: Scrollbar(
        controller: _verticalScrollController,
        thumbVisibility: true,
        trackVisibility: true,
        child: Scrollbar(
          controller: _horizontalScrollController,
          thumbVisibility: true,
          trackVisibility: true,
          notificationPredicate: (notification) => notification.depth == 1,
          child: SingleChildScrollView(
            controller: _verticalScrollController,
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              controller: _horizontalScrollController,
              scrollDirection: Axis.horizontal,
              child: DataTable(
          headingRowColor: MaterialStateProperty.all(Palette.grey100),
          dataRowMinHeight: 56,
          dataRowMaxHeight: 72,
          horizontalMargin: AppSpacing.md,
          columnSpacing: AppSpacing.lg,
          columns: [
            DataColumn(
              label: Text(
                'Status',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'User Name',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Display Name',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Email',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Role',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Department',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'User Type',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Organization',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Actions',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Palette.grey700,
                ),
              ),
            ),
          ],
          rows: widget.users.map((user) {
            final isHovered = _hoveredUserId == user.id;
            final isSelected = _selectedUserId == user.id;

            return DataRow(
              selected: isSelected,
              onSelectChanged: (_) => _handleRowTap(user),
              color: MaterialStateProperty.resolveWith<Color?>((states) {
                if (states.contains(MaterialState.selected)) {
                  return Palette.primary.withOpacity(0.08);
                }
                if (states.contains(MaterialState.hovered)) {
                  return Palette.grey100;
                }
                return null;
              }),
              cells: [
                DataCell(
                  ui.Badge(
                    label: user.active ? 'Active' : 'Inactive',
                    variant: user.active
                        ? ui.BadgeVariant.success
                        : ui.BadgeVariant.secondary,
                    dot: true,
                  ),
                ),
                DataCell(
                  Text(
                    user.userName,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    user.displayName,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
                DataCell(
                  Text(
                    user.email,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Palette.info,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    user.role,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
                DataCell(
                  Text(
                    user.department,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
                DataCell(
                  Text(
                    user.userType,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
                DataCell(
                  Text(
                    user.organization,
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit icon
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) => setState(() => _hoveredUserId = user.id),
                        onExit: (_) => setState(() => _hoveredUserId = null),
                        child: IconButton(
                          icon: Icon(
                            Icons.edit_outlined,
                            size: 20,
                            color: isHovered ? Palette.primary : Palette.grey600,
                          ),
                          tooltip: 'View/Edit User',
                          onPressed: () => _handleRowTap(user),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                      AppSpacing.gapHorizontalSM,
                      // Delete icon
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) =>
                            setState(() => _hoveredDeleteUserId = user.id),
                        onExit: (_) =>
                            setState(() => _hoveredDeleteUserId = null),
                        child: IconButton(
                          icon: Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: _hoveredDeleteUserId == user.id
                                ? Palette.error
                                : Palette.grey600,
                          ),
                          tooltip: 'Delete User',
                          onPressed: () => _handleDeleteUser(user),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleRowTap(HidUser user) {
    setState(() {
      _selectedUserId = user.id;
    });
    UserDetailDialog.show(context, user);
  }

  Future<void> _handleDeleteUser(HidUser user) async {
    final confirmed = await DeleteConfirmationDialog.show(
      context,
      title: 'Delete User?',
      message: 'Are you sure you want to delete this user?',
      userName: user.displayName,
      userIdentifier: user.userName,
    );

    if (confirmed == true && mounted) {
      context.read<HidUsersBloc>().add(DeleteUserEvent(user.id));
    }
  }
}
