import 'package:cds_web_app/clean/core/common/widgets/ui/toast.dart';
import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/app_text_styles.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:cds_web_app/clean/core/utils/ui/responsive_layout.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/create_user_request.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/bloc/hid_users_bloc.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/user_confirmation_form.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/username_search_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Modern dialog for creating a new HID user
/// Features:
/// - Responsive layout (desktop modal, mobile full-screen)
/// - Form validation and state management
/// - Success/error handling with toasts
/// - Material Design 3 styling
class UserCreateDialog extends StatefulWidget {
  const UserCreateDialog({super.key});

  @override
  State<UserCreateDialog> createState() => _UserCreateDialogState();

  /// Show the user create dialog
  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const UserCreateDialog(),
    );
  }
}

class _UserCreateDialogState extends State<UserCreateDialog>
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
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleClose() {
    Navigator.of(context).pop();
  }

  void _handleSearch(String username) {
    context.read<HidUsersBloc>().add(SearchUserEvent(username));
  }

  void _handleBack() {
    setState(() {
      _currentStep = 0;
      _searchedUser = null;
    });
  }

  void _handleCreate({
    required String userType,
    required String? photo,
  }) {
    if (_searchedUser == null) return;

    final request = CreateUserRequest(
      username: _searchedUser!.username,
      firstName: _searchedUser!.firstName,
      lastName: _searchedUser!.lastName,
      email: _searchedUser!.email,
      department: _searchedUser!.department,
      businessUnit: _searchedUser!.businessUnit,
      title: _searchedUser!.title,
      internal: _searchedUser!.internal,
      photo: photo,
    );

    context.read<HidUsersBloc>().add(CreateUserEvent(request));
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
        } else if (state is UserCreateSuccess) {
          AppToast.showSuccess(
            context,
            'User created successfully',
          );
          // Close dialog and refresh list
          Navigator.of(context).pop();
          context.read<HidUsersBloc>().add(RefreshUsers());
        } else if (state is UserCreateError) {
          // Check if it's a duplicate username error (409)
          if (state.message.contains('already exists')) {
            AppToast.showError(
              context,
              'User already exists in HID system.',
            );
          } else {
            AppToast.showError(
              context,
              state.message,
            );
          }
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
          title: Text('Create New User', style: AppTextStyles.headlineMedium),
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
              Icons.person_add,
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
                  'Create New HID User',
                  style: AppTextStyles.headlineLarge,
                ),
                AppSpacing.gapVerticalXS,
                Text(
                  'Add a new user to the HID Origo system',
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
        // Show loading indicator during search or create
        if (state is UserSearchInProgress || state is UserCreateInProgress) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                AppSpacing.gapVerticalMD,
                Text(
                  state is UserSearchInProgress
                      ? 'Searching user...'
                      : 'Creating user...',
                  style: AppTextStyles.bodyLarge,
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: AppSpacing.paddingLG,
          child: _currentStep == 0
              ? UsernameSearchForm(
                  onSearch: _handleSearch,
                  onCancel: _handleClose,
                )
              : UserConfirmationForm(
                  user: _searchedUser!,
                  onCreate: _handleCreate,
                  onBack: _handleBack,
                  onCancel: _handleClose,
                ),
        );
      },
    );
  }
}
