import 'package:cds_web_app/clean/core/common/widgets/ui/badge.dart' as ui;
import 'package:cds_web_app/clean/core/common/widgets/ui/toast.dart';
import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/app_text_styles.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:cds_web_app/clean/core/utils/ui/responsive_layout.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/hid_user_pass.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user_qr_code.dart';
import 'package:cds_web_app/clean/features/hid_users/data/data_sources/hid_users_data_source.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/bloc/hid_users_bloc.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/user_edit_dialog.dart';
import 'package:cds_web_app/clean/features/hid_users/presentation/widgets/user_qr_code_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

/// Modern dialog for viewing and editing HID user details
/// Features:
/// - Responsive layout (desktop modal, mobile full-screen)
/// - Toggle between View and Edit modes
/// - Section-based organization
/// - Material Design 3 styling
class UserDetailDialog extends StatefulWidget {
  final HidUser user;

  const UserDetailDialog({
    super.key,
    required this.user,
  });

  @override
  State<UserDetailDialog> createState() => _UserDetailDialogState();

  /// Show the user detail dialog
  static Future<void> show(BuildContext context, HidUser user) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => UserDetailDialog(user: user),
    );
  }
}

class _UserDetailDialogState extends State<UserDetailDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Passes state
  bool _isLoadingPasses = false;
  List<HidUserPass> _passes = [];
  String? _passesError;

  // QR Code state
  bool _isLoadingQRCode = false;
  UserQRCode? _qrCode;
  String? _qrCodeError;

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
    _loadUserPasses();
    _loadUserQRCode();
  }

  Future<void> _loadUserPasses() async {
    setState(() {
      _isLoadingPasses = true;
      _passesError = null;
    });

    try {
      final dataSource = GetIt.instance<HidUsersDataSource>();
      final response = await dataSource.getUserPasses(
        userId: widget.user.id,
        status: 'ACTIVE',
      );

      if (mounted) {
        setState(() {
          _passes = response.passes;
          _isLoadingPasses = false;
        });
      }
    } catch (e) {
      print('[UserDetailDialog] Error loading passes: $e');
      if (mounted) {
        setState(() {
          _passesError = 'Failed to load mobile credentials';
          _isLoadingPasses = false;
        });
      }
    }
  }

  Future<void> _loadUserQRCode() async {
    setState(() {
      _isLoadingQRCode = true;
      _qrCodeError = null;
    });

    try {
      final dataSource = GetIt.instance<HidUsersDataSource>();
      final qrCode = await dataSource.getQRCodeByUsername(
        username: widget.user.userName,
      );

      if (mounted) {
        setState(() {
          _qrCode = qrCode;
          _isLoadingQRCode = false;
        });
      }
    } catch (e) {
      print('[UserDetailDialog] Error loading QR code: $e');
      if (mounted) {
        setState(() {
          _qrCodeError = 'Failed to load QR code';
          _isLoadingQRCode = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _openEditDialog() async {
    await UserEditDialog.show(context, widget.user);
    // Reload passes after edit (user may have been updated)
    _loadUserPasses();
  }

  void _handleClose() {
    Navigator.of(context).pop();
  }

  Future<void> _handleDeleteUser() async {
    final confirmed = await DeleteConfirmationDialog.show(
      context,
      title: 'Delete User?',
      message: 'Are you sure you want to delete this user?',
      userName: widget.user.displayName,
      userIdentifier: widget.user.userName,
    );

    if (confirmed == true && mounted) {
      context.read<HidUsersBloc>().add(DeleteUserEvent(widget.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HidUsersBloc, HidUsersState>(
      listener: (context, state) {
        if (state is UserDeleteSuccess) {
          AppToast.showSuccess(
            context,
            'User deleted successfully',
          );
          // Close dialog and refresh list
          Navigator.of(context).pop();
          context.read<HidUsersBloc>().add(RefreshUsers());
        } else if (state is UserDeleteError) {
          AppToast.showError(
            context,
            state.message,
          );
        } else if (state is PassRevokeSuccess) {
          AppToast.showSuccess(
            context,
            'Mobile credential revoked successfully',
          );
          // Reload passes to update the list
          _loadUserPasses();
        } else if (state is PassRevokeError) {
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
          title: Text('User Details', style: AppTextStyles.headlineMedium),
          actions: _buildActions(),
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
              color: widget.user.active ? Palette.successLight : Palette.grey200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              color: widget.user.active ? Palette.success : Palette.grey600,
              size: 28,
            ),
          ),
          AppSpacing.gapHorizontalMD,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.user.displayName,
                  style: AppTextStyles.headlineLarge,
                ),
                AppSpacing.gapVerticalXS,
                Row(
                  children: [
                    ui.Badge(
                      label: widget.user.active ? 'Active' : 'Inactive',
                      variant: widget.user.active
                          ? ui.BadgeVariant.success
                          : ui.BadgeVariant.secondary,
                      dot: true,
                    ),
                    AppSpacing.gapHorizontalSM,
                    Text(
                      widget.user.userName,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ..._buildActions(),
          AppSpacing.gapHorizontalSM,
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _handleClose,
            tooltip: 'Close (Esc)',
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActions() {
    return [
      BlocBuilder<HidUsersBloc, HidUsersState>(
        builder: (context, state) {
          final isDeleting = state is UserDeleteInProgress;
          return OutlinedButton.icon(
            onPressed: isDeleting ? null : _handleDeleteUser,
            icon: isDeleting
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Palette.error,
                    ),
                  )
                : const Icon(Icons.delete_outline, size: 18),
            label: Text(
              isDeleting ? 'Deleting...' : 'Delete',
              style: AppTextStyles.button,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: Palette.error,
              side: BorderSide(color: Palette.error),
            ),
          );
        },
      ),
      AppSpacing.gapHorizontalSM,
      ElevatedButton.icon(
        onPressed: _openEditDialog,
        icon: const Icon(Icons.edit, size: 18),
        label: Text('Edit User', style: AppTextStyles.button),
        style: ElevatedButton.styleFrom(
          backgroundColor: Palette.primary,
          foregroundColor: Palette.white,
        ),
      ),
    ];
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: AppSpacing.paddingLG,
      child: _buildViewMode(),
    );
  }

  Widget _buildViewMode() {
    return Column(
      key: ValueKey('view_${widget.user.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoSection(
          title: 'Account Information',
          icon: Icons.account_circle,
          children: [
            _buildInfoRow('User ID', widget.user.id, isReadOnly: true),
            _buildInfoRow('Username', widget.user.userName, isReadOnly: true),
            _buildInfoRow('Display Name', widget.user.displayName),
            _buildInfoRow('Email', widget.user.email, isEmail: true),
          ],
        ),
        AppSpacing.gapVerticalLG,
        _buildInfoSection(
          title: 'Organization Details',
          icon: Icons.business,
          children: [
            _buildInfoRow('Role', widget.user.role),
            _buildInfoRow('Department', widget.user.department),
            _buildInfoRow('User Type', widget.user.userType),
            _buildInfoRow('Organization', widget.user.organization),
          ],
        ),
        AppSpacing.gapVerticalLG,
        _buildInfoSection(
          title: 'Account Status',
          icon: Icons.info_outline,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Status',
                    style: AppTextStyles.labelLarge,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: widget.user.active
                        ? Palette.successLight
                        : Palette.grey200,
                    borderRadius: AppSpacing.borderRadiusMD,
                    border: Border.all(
                      color: widget.user.active
                          ? Palette.success.withOpacity(0.3)
                          : Palette.grey300,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color:
                              widget.user.active ? Palette.success : Palette.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      AppSpacing.gapHorizontalSM,
                      Text(
                        widget.user.active ? 'Active' : 'Inactive',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: widget.user.active
                              ? Palette.success
                              : Palette.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        AppSpacing.gapVerticalLG,
        _buildHidPassesSection(),
        AppSpacing.gapVerticalLG,
        _buildQRCodeSection(),
      ],
    );
  }

  Widget _buildHidPassesSection() {
    return _buildInfoSection(
      title: 'Mobile Credentials',
      icon: Icons.smartphone,
      children: [
        if (_isLoadingPasses)
          Center(
            child: Padding(
              padding: AppSpacing.paddingMD,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Palette.primary,
              ),
            ),
          )
        else if (_passesError != null)
          Container(
            padding: AppSpacing.paddingMD,
            decoration: BoxDecoration(
              color: Palette.errorLight,
              borderRadius: AppSpacing.borderRadiusSM,
              border: Border.all(color: Palette.error.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Palette.error, size: 20),
                AppSpacing.gapHorizontalSM,
                Expanded(
                  child: Text(
                    _passesError!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Palette.error,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (_passes.isEmpty)
          Container(
            padding: AppSpacing.paddingMD,
            decoration: BoxDecoration(
              color: Palette.grey100,
              borderRadius: AppSpacing.borderRadiusSM,
              border: Border.all(color: Palette.grey300),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Palette.textSecondary, size: 20),
                AppSpacing.gapHorizontalSM,
                Text(
                  'No mobile credentials registered',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Palette.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ..._passes.map((pass) => _buildPassCard(pass)).toList(),
      ],
    );
  }

  Widget _buildPassCard(HidUserPass pass) {
    final isPhone = pass.deviceType == 'PHONE';
    final icon = isPhone ? Icons.phone_iphone : Icons.watch;
    final deviceLabel = isPhone ? 'PHONE' : 'WATCH';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: AppSpacing.paddingMD,
      decoration: BoxDecoration(
        color: Palette.white,
        borderRadius: AppSpacing.borderRadiusSM,
        border: Border.all(color: Palette.grey300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Palette.infoLight,
                  borderRadius: AppSpacing.borderRadiusSM,
                ),
                child: Icon(icon, color: Palette.info, size: 20),
              ),
              AppSpacing.gapHorizontalSM,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          deviceLabel,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        AppSpacing.gapHorizontalSM,
                        ui.Badge(
                          label: pass.platformType.replaceAll('_', ' '),
                          variant: ui.BadgeVariant.info,
                        ),
                      ],
                    ),
                    AppSpacing.gapVerticalXS,
                    Text(
                      'Card #${pass.cardNumber} • Keyset: ${pass.keyset}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _handleRevokePass(pass),
                icon: const Icon(Icons.block, size: 16),
                label: const Text('Revoke'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Palette.error,
                  side: BorderSide(color: Palette.error),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleRevokePass(HidUserPass pass) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Palette.warning, size: 24),
            AppSpacing.gapHorizontalSM,
            Text('Revoke Mobile Credential?', style: AppTextStyles.headlineMedium),
          ],
        ),
        content: Text(
          'Are you sure you want to revoke this ${pass.deviceType.toLowerCase()} pass? This action cannot be undone.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Cancel', style: AppTextStyles.button),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.error,
              foregroundColor: Palette.white,
            ),
            child: Text('Revoke', style: AppTextStyles.button),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<HidUsersBloc>().add(RevokePassEvent(pass.passId));
    }
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 0,
      color: Palette.grey50,
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.borderRadiusMD,
        side: BorderSide(color: Palette.grey300, width: 1),
      ),
      child: Padding(
        padding: AppSpacing.paddingLG,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Palette.primary),
                AppSpacing.gapHorizontalSM,
                Text(
                  title,
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: Palette.primary,
                  ),
                ),
              ],
            ),
            AppSpacing.gapVerticalMD,
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isReadOnly = false,
    bool isEmail = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Row(
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelLarge,
                ),
                if (isReadOnly) ...[
                  AppSpacing.gapHorizontalXS,
                  Tooltip(
                    message: 'This field cannot be edited',
                    child: Icon(
                      Icons.lock_outline,
                      size: 14,
                      color: Palette.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          AppSpacing.gapHorizontalMD,
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isReadOnly ? Palette.grey100 : Palette.white,
                borderRadius: AppSpacing.borderRadiusSM,
                border: Border.all(
                  color: isReadOnly ? Palette.grey300 : Palette.grey200,
                ),
              ),
              child: Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isEmail ? Palette.info : Palette.textPrimary,
                  fontWeight: isReadOnly ? FontWeight.w400 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRCodeSection() {
    return _buildInfoSection(
      title: 'QR Code Access',
      icon: Icons.qr_code_2,
      children: [
        if (_isLoadingQRCode)
          Center(
            child: Padding(
              padding: AppSpacing.paddingMD,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Palette.primary,
              ),
            ),
          )
        else if (_qrCodeError != null)
          Container(
            padding: AppSpacing.paddingMD,
            decoration: BoxDecoration(
              color: Palette.errorLight,
              borderRadius: AppSpacing.borderRadiusSM,
              border: Border.all(color: Palette.error.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Palette.error, size: 20),
                AppSpacing.gapHorizontalSM,
                Expanded(
                  child: Text(
                    _qrCodeError!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Palette.error,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (_qrCode == null)
          Container(
            padding: AppSpacing.paddingMD,
            decoration: BoxDecoration(
              color: Palette.grey100,
              borderRadius: AppSpacing.borderRadiusSM,
              border: Border.all(color: Palette.grey300),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Palette.textSecondary, size: 20),
                AppSpacing.gapHorizontalSM,
                Text(
                  'No QR code assigned to this user',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Palette.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          UserQRCodeCard(qrCode: _qrCode!),
      ],
    );
  }
}
