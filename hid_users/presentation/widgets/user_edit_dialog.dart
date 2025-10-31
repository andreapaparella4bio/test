import 'package:cds_web_app/clean/core/common/widgets/ui/toast.dart';
import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/app_text_styles.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:cds_web_app/clean/core/utils/ui/responsive_layout.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/update_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/bloc/hid_users_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Modern dialog for editing HID user
/// Features:
/// - 2-step wizard: Load user data → Confirm changes
/// - Fetches latest data from GET /users API
/// - Updates via PUT /hid-user/{userId}
/// - Material Design 3 styling
class UserEditDialog extends StatefulWidget {
  final HidUser hidUser;

  const UserEditDialog({
    super.key,
    required this.hidUser,
  });

  @override
  State<UserEditDialog> createState() => _UserEditDialogState();

  /// Show the user edit dialog
  static Future<void> show(BuildContext context, HidUser hidUser) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => UserEditDialog(hidUser: hidUser),
    );
  }
}

class _UserEditDialogState extends State<UserEditDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _currentStep = 0;
  User? _searchedUser;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();

    // Automatically search for user data
    _handleSearch();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleClose() {
    Navigator.of(context).pop();
  }

  void _handleSearch() {
    context.read<HidUsersBloc>().add(SearchUserEvent(widget.hidUser.userName));
  }

  void _handleBack() {
    setState(() {
      _currentStep = 0;
      _searchedUser = null;
    });
  }

  void _handleUpdate() {
    if (_searchedUser == null) return;

    final request = UpdateUserRequest(
      userId: widget.hidUser.id,
      username: _searchedUser!.username,
      firstName: _searchedUser!.firstName,
      lastName: _searchedUser!.lastName,
      email: _searchedUser!.email,
      department: _searchedUser!.department,
      businessUnit: _searchedUser!.businessUnit,
      title: _searchedUser!.title,
      internal: _searchedUser!.internal,
    );

    context.read<HidUsersBloc>().add(UpdateUserEvent(request));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HidUsersBloc, HidUsersState>(
      listener: (context, state) {
        if (state is UserSearchSuccess) {
          setState(() {
            _searchedUser = state.user;
            _currentStep = 1;
          });
        } else if (state is UserSearchError) {
          AppToast.showError(
            context,
            'User not found: ${state.message}',
          );
          // Close dialog if user not found
          Navigator.of(context).pop();
        } else if (state is UserUpdateSuccess) {
          AppToast.showSuccess(
            context,
            'User updated successfully',
          );
          // Close dialog and refresh list
          Navigator.of(context).pop();
          context.read<HidUsersBloc>().add(RefreshUsers());
        } else if (state is UserUpdateError) {
          AppToast.showError(
            context,
            state.message,
          );
        }
      },
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ResponsiveLayout(
          mobileWidth: 600,
          tabletWidth: 1100,
          mobileLayout: _buildMobileLayout(),
          tabletLayout: _buildDesktopLayout(),
          desktopLayout: _buildDesktopLayout(),
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _handleClose,
          ),
          title: Text('Edit User', style: AppTextStyles.headlineMedium),
        ),
        body: _buildContent(),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusLG,
      ),
      child: Container(
        width: 900,
        constraints: const BoxConstraints(maxHeight: 800),
        decoration: BoxDecoration(
          color: Palette.surfaceLight,
          borderRadius: AppSpacing.borderRadiusLG,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: AppSpacing.paddingLG,
      decoration: BoxDecoration(
        color: Palette.grey50,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppSpacing.radiusLG),
          topRight: Radius.circular(AppSpacing.radiusLG),
        ),
        border: Border(
          bottom: BorderSide(color: Palette.grey300, width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: AppSpacing.paddingMD,
            decoration: BoxDecoration(
              color: Palette.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.edit,
              color: Palette.primary,
              size: 28,
            ),
          ),
          AppSpacing.gapHorizontalMD,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Edit HID User',
                  style: AppTextStyles.headlineLarge,
                ),
                AppSpacing.gapVerticalXS,
                Text(
                  'Update user information in HID Origo system',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _handleClose,
            tooltip: 'Close (Esc)',
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<HidUsersBloc, HidUsersState>(
      builder: (context, state) {
        // Show loading indicator during search or update
        if (state is UserSearchInProgress || state is UserUpdateInProgress) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                AppSpacing.gapVerticalMD,
                Text(
                  state is UserSearchInProgress
                      ? 'Loading user data...'
                      : 'Updating user...',
                  style: AppTextStyles.bodyLarge,
                ),
              ],
            ),
          );
        }

        // Show confirmation form after data loaded
        if (_currentStep == 1 && _searchedUser != null) {
          return _buildConfirmationForm();
        }

        // Default: show loading state
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              AppSpacing.gapVerticalMD,
              Text(
                'Loading user data...',
                style: AppTextStyles.bodyLarge,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConfirmationForm() {
    return SingleChildScrollView(
      padding: AppSpacing.paddingLG,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Confirm User Details',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          AppSpacing.gapVerticalMD,
          Text(
            'Review the user information from the database',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          AppSpacing.gapVerticalLG,
          _buildReadOnlyField('Username', _searchedUser!.username),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('First Name', _searchedUser!.firstName),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Last Name', _searchedUser!.lastName),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Email', _searchedUser!.email),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Department', _searchedUser!.department),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Business Unit', _searchedUser!.businessUnit),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Title', _searchedUser!.title),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField(
            'Internal',
            _searchedUser!.internal == 1 ? 'Yes' : 'No',
          ),
          AppSpacing.gapVerticalLG,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: _handleClose,
                child: const Text('Cancel'),
              ),
              AppSpacing.gapHorizontalMD,
              FilledButton(
                onPressed: _handleUpdate,
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value) {
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      enabled: false,
    );
  }
}
