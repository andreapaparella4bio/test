import 'package:cds_web_app/clean/core/common/widgets/ui/toast.dart';
import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/app_text_styles.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:cds_web_app/clean/core/utils/ui/responsive_layout.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/bloc/hid_users_bloc.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/empty_state.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/pagination_controls.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/table_skeleton_loader.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/user_create_dialog.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/users_data_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HidUsersPage extends StatefulWidget {
  const HidUsersPage({super.key});

  @override
  State<HidUsersPage> createState() => _HidUsersPageState();
}

class _HidUsersPageState extends State<HidUsersPage> {
  @override
  void initState() {
    super.initState();
    // Fetch initial users
    context.read<HidUsersBloc>().add(FetchAllUsers());
  }

  void _showCreateUserDialog(BuildContext context) {
    UserCreateDialog.show(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsiveLayout(
        desktopLayout: _buildDesktopLayout(),
        mobileLayout: _buildMobileLayout(),
        tabletLayout: _buildDesktopLayout(),
        mobileWidth: 870,
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Container(
      color: Palette.backgroundLight,
      child: Padding(
        padding: AppSpacing.paddingLG,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HID Users',
                      style: AppTextStyles.displaySmall,
                    ),
                    AppSpacing.gapVerticalXS,
                    Text(
                      'Manage users from HID Origo (Mobile Identities) platform',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Palette.textSecondary,
                      ),
                    ),
                  ],
                ),
                BlocBuilder<HidUsersBloc, HidUsersState>(
                  builder: (context, state) {
                    return Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: state is! HidUsersLoading
                              ? () => _showCreateUserDialog(context)
                              : null,
                          icon: const Icon(Icons.add, size: 20),
                          label: Text('Create User', style: AppTextStyles.button),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Palette.primary,
                            foregroundColor: Palette.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                          ),
                        ),
                        AppSpacing.gapHorizontalMD,
                        IconButton(
                          onPressed: state is! HidUsersLoading
                              ? () {
                                  context.read<HidUsersBloc>().add(RefreshUsers());
                                }
                              : null,
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Refresh users',
                          color: Palette.primary,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
            AppSpacing.gapVerticalLG,

            // Content
            Expanded(
              child: BlocConsumer<HidUsersBloc, HidUsersState>(
                listener: (context, state) {
                  if (state is HidUsersError) {
                    AppToast.showError(
                      context,
                      state.message,
                    );
                  } else if (state is UserDeleteSuccess) {
                    AppToast.showSuccess(
                      context,
                      'User deleted successfully',
                    );
                    // Refresh the user list
                    context.read<HidUsersBloc>().add(RefreshUsers());
                  } else if (state is UserDeleteError) {
                    AppToast.showError(
                      context,
                      state.message,
                    );
                  }
                },
                builder: (context, state) {
                  if (state is HidUsersLoading) {
                    return const TableSkeletonLoader();
                  } else if (state is HidUsersLoaded) {
                    if (state.response.resources.isEmpty) {
                      return EmptyState(
                        title: 'No Users Found',
                        message:
                            'There are no users available in the HID system.',
                        icon: Icons.people_outline,
                        onAction: () {
                          context.read<HidUsersBloc>().add(RefreshUsers());
                        },
                        actionLabel: 'Refresh',
                      );
                    }

                    return Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: UsersDataTable(
                              users: state.response.resources,
                            ),
                          ),
                        ),
                        AppSpacing.gapVerticalMD,
                        PaginationControls(
                          currentPage: state.response.currentPage,
                          totalPages: state.response.totalPages,
                          totalResults: state.response.totalResults,
                          itemsPerPage: state.response.itemsPerPage,
                          currentPageSize: state.currentPageSize,
                          hasNextPage: state.response.hasNextPage,
                          hasPreviousPage: state.response.hasPreviousPage,
                          onPreviousPage: () {
                            context
                                .read<HidUsersBloc>()
                                .add(ChangePage(state.response.currentPage - 1));
                          },
                          onNextPage: () {
                            context
                                .read<HidUsersBloc>()
                                .add(ChangePage(state.response.currentPage + 1));
                          },
                          onPageSizeChange: (newSize) {
                            context
                                .read<HidUsersBloc>()
                                .add(ChangePageSize(newSize));
                          },
                        ),
                      ],
                    );
                  } else if (state is HidUsersError) {
                    return EmptyState(
                      title: 'Error Loading Users',
                      message: state.message,
                      icon: Icons.error_outline,
                      onAction: () {
                        context.read<HidUsersBloc>().add(RefreshUsers());
                      },
                      actionLabel: 'Retry',
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Container(
      color: Palette.backgroundLight,
      child: Padding(
        padding: AppSpacing.paddingMD,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'HID Users',
              style: AppTextStyles.headlineLarge,
            ),
            AppSpacing.gapVerticalXS,
            Text(
              'Manage HID users',
              style: AppTextStyles.bodySmall.copyWith(
                color: Palette.textSecondary,
              ),
            ),
            AppSpacing.gapVerticalMD,

            // Content
            Expanded(
              child: BlocConsumer<HidUsersBloc, HidUsersState>(
                listener: (context, state) {
                  if (state is HidUsersError) {
                    AppToast.showError(
                      context,
                      state.message,
                    );
                  } else if (state is UserDeleteSuccess) {
                    AppToast.showSuccess(
                      context,
                      'User deleted successfully',
                    );
                    // Refresh the user list
                    context.read<HidUsersBloc>().add(RefreshUsers());
                  } else if (state is UserDeleteError) {
                    AppToast.showError(
                      context,
                      state.message,
                    );
                  }
                },
                builder: (context, state) {
                  if (state is HidUsersLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (state is HidUsersLoaded) {
                    if (state.response.resources.isEmpty) {
                      return EmptyState(
                        title: 'No Users Found',
                        message: 'There are no users available.',
                        icon: Icons.people_outline,
                        onAction: () {
                          context.read<HidUsersBloc>().add(RefreshUsers());
                        },
                        actionLabel: 'Refresh',
                      );
                    }

                    return Column(
                      children: [
                        Expanded(
                          child: ListView.builder(
                            itemCount: state.response.resources.length,
                            itemBuilder: (context, index) {
                              final user = state.response.resources[index];
                              return Card(
                                margin: AppSpacing.paddingVerticalSM,
                                child: ListTile(
                                  title: Text(
                                    user.displayName,
                                    style: AppTextStyles.titleLarge,
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      AppSpacing.gapVerticalXS,
                                      Text(user.email),
                                      Text(
                                        '${user.role} • ${user.department}',
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: user.active
                                          ? Palette.successLight
                                          : Palette.grey200,
                                      borderRadius: AppSpacing.borderRadiusMD,
                                    ),
                                    child: Text(
                                      user.active ? 'Active' : 'Inactive',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: user.active
                                            ? Palette.success
                                            : Palette.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        AppSpacing.gapVerticalMD,
                        PaginationControls(
                          currentPage: state.response.currentPage,
                          totalPages: state.response.totalPages,
                          totalResults: state.response.totalResults,
                          itemsPerPage: state.response.itemsPerPage,
                          currentPageSize: state.currentPageSize,
                          hasNextPage: state.response.hasNextPage,
                          hasPreviousPage: state.response.hasPreviousPage,
                          onPreviousPage: () {
                            context
                                .read<HidUsersBloc>()
                                .add(ChangePage(state.response.currentPage - 1));
                          },
                          onNextPage: () {
                            context
                                .read<HidUsersBloc>()
                                .add(ChangePage(state.response.currentPage + 1));
                          },
                          onPageSizeChange: (newSize) {
                            context
                                .read<HidUsersBloc>()
                                .add(ChangePageSize(newSize));
                          },
                        ),
                      ],
                    );
                  } else if (state is HidUsersError) {
                    return EmptyState(
                      title: 'Error Loading Users',
                      message: state.message,
                      icon: Icons.error_outline,
                      onAction: () {
                        context.read<HidUsersBloc>().add(RefreshUsers());
                      },
                      actionLabel: 'Retry',
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
