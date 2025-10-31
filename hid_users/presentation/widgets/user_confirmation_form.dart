import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/features/hid_users/domain/entities/user.dart';
import 'package:flutter/material.dart';

class UserConfirmationForm extends StatefulWidget {
  final User user;
  final void Function({
    required String userType,
    required String? photo,
  }) onCreate;
  final VoidCallback onBack;
  final VoidCallback onCancel;

  const UserConfirmationForm({
    super.key,
    required this.user,
    required this.onCreate,
    required this.onBack,
    required this.onCancel,
  });

  @override
  State<UserConfirmationForm> createState() => _UserConfirmationFormState();
}

class _UserConfirmationFormState extends State<UserConfirmationForm> {
  final _formKey = GlobalKey<FormState>();
  String _userType = 'MOBILE_IDENTITY';
  final _photoController = TextEditingController();

  @override
  void dispose() {
    _photoController.dispose();
    super.dispose();
  }

  void _handleCreate() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onCreate(
        userType: _userType,
        photo: _photoController.text.trim().isEmpty
            ? null
            : _photoController.text.trim(),
      );
    }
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

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Confirm User Details',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          AppSpacing.gapVerticalMD,
          Text(
            'Review the user information and select the user type',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          AppSpacing.gapVerticalLG,
          _buildReadOnlyField('Username', widget.user.username),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('First Name', widget.user.firstName),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Last Name', widget.user.lastName),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Email', widget.user.email),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Department', widget.user.department),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Business Unit', widget.user.businessUnit),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField('Title', widget.user.title),
          AppSpacing.gapVerticalMD,
          _buildReadOnlyField(
            'Internal',
            widget.user.internal == 1 ? 'Yes' : 'No',
          ),
          AppSpacing.gapVerticalLG,
          DropdownButtonFormField<String>(
            value: _userType,
            decoration: const InputDecoration(
              labelText: 'User Type *',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'MOBILE_IDENTITY',
                child: Text('Mobile Identity'),
              ),
              DropdownMenuItem(
                value: 'CARD',
                child: Text('Card'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _userType = value;
                });
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'User type is required';
              }
              return null;
            },
          ),
          AppSpacing.gapVerticalMD,
          TextFormField(
            controller: _photoController,
            decoration: const InputDecoration(
              labelText: 'Photo URL (Optional)',
              hintText: 'Enter photo URL',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          AppSpacing.gapVerticalLG,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: widget.onCancel,
                    child: const Text('Cancel'),
                  ),
                  AppSpacing.gapHorizontalMD,
                  FilledButton(
                    onPressed: _handleCreate,
                    child: const Text('Create User'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
