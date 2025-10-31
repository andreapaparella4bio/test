import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class UsernameSearchForm extends StatefulWidget {
  final void Function(String username) onSearch;
  final VoidCallback onCancel;

  const UsernameSearchForm({
    super.key,
    required this.onSearch,
    required this.onCancel,
  });

  @override
  State<UsernameSearchForm> createState() => _UsernameSearchFormState();
}

class _UsernameSearchFormState extends State<UsernameSearchForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _handleSearch() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSearch(_usernameController.text.trim());
    }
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
            'Search User',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          AppSpacing.gapVerticalMD,
          Text(
            'Enter the username to search for the user in the system',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          AppSpacing.gapVerticalLG,
          TextFormField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: 'Username',
              hintText: 'Enter username',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
            textInputAction: TextInputAction.search,
            onFieldSubmitted: (_) => _handleSearch(),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Username is required';
              }
              return null;
            },
          ),
          AppSpacing.gapVerticalLG,
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: widget.onCancel,
                child: const Text('Cancel'),
              ),
              AppSpacing.gapHorizontalMD,
              FilledButton(
                onPressed: _handleSearch,
                child: const Text('Search'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
