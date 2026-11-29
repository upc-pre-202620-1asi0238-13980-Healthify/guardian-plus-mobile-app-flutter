import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/profile/domain/user_profile.dart';
import 'package:guardian_plus_app/features/profile/presentation/common/profile_ui.dart';
import 'package:guardian_plus_app/features/profile/presentation/personal_data/personal_data_view_model.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

class PersonalDataPage extends StatefulWidget {
  final PersonalDataViewModel viewModel;
  final VoidCallback onBack;
  final ValueChanged<UserProfile>? onProfileUpdated;

  const PersonalDataPage({
    super.key,
    required this.viewModel,
    required this.onBack,
    this.onProfileUpdated,
  });

  @override
  State<PersonalDataPage> createState() => _PersonalDataPageState();
}

class _PersonalDataPageState extends State<PersonalDataPage> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  bool _controllersInitialized = false;

  @override
  void initState() {
    super.initState();

    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();

    widget.viewModel.addListener(_handleViewModelChange);
    widget.viewModel.load();
  }

  void _handleViewModelChange() {
    if (!_controllersInitialized && widget.viewModel.profile != null) {
      final profile = widget.viewModel.profile!;

      _firstNameController.text = profile.firstName;
      _lastNameController.text = profile.lastName;
      _phoneController.text = profile.phoneNumber;

      _controllersInitialized = true;
    }

    _emailController.text = widget.viewModel.email ?? '';

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_handleViewModelChange);
    widget.viewModel.dispose();

    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();

    super.dispose();
  }

  Future<void> _save() async {
    final result = await widget.viewModel.save(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      phoneNumber: _phoneController.text,
    );

    if (mounted && result != null) {
      widget.onProfileUpdated?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.viewModel;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  ProfileTopBar(
                    title: l10n.profilePersonalData,
                    subtitle: l10n.profilePersonalDataSubtitle,
                    onBack: widget.onBack,
                  ),
                  const SizedBox(height: 24),

                  ProfileSectionTitle(title: l10n.profilePersonalInfoSection),

                  ProfileCard(
                    child: Column(
                      children: [
                        _ProfileTextField(
                          controller: _firstNameController,
                          label: l10n.profileFirstNames,
                          icon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 16),
                        _ProfileTextField(
                          controller: _lastNameController,
                          label: l10n.profileLastNames,
                          icon: Icons.badge_outlined,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  ProfileSectionTitle(title: l10n.profileContactSection),

                  ProfileCard(
                    child: Column(
                      children: [
                        if (state.email != null) ...[
                          _ProfileTextField(
                            controller: _emailController,
                            label: l10n.authEmail,
                            icon: Icons.email_outlined,
                            readOnly: true,
                          ),
                          const SizedBox(height: 16),
                        ],
                        _ProfileTextField(
                          controller: _phoneController,
                          label: l10n.profilePhone,
                          keyboardType: TextInputType.phone,
                          icon: Icons.phone_outlined,
                        ),
                      ],
                    ),
                  ),

                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    _MessageCard(message: l10n.profileDataError, error: true),
                  ],

                  if (state.successMessage != null) ...[
                    const SizedBox(height: 16),
                    _MessageCard(message: l10n.profileDataSuccess),
                  ],

                  const SizedBox(height: 24),

                  FilledButton(
                    onPressed: state.isSaving ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: state.isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.profileSaveChanges),
                  ),

                  const SizedBox(height: 14),

                  ProfileInfoBanner(text: l10n.profilePersonalInfoBanner),
                ],
              ),
      ),
    );
  }
}

class _ProfileTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool readOnly;

  const _ProfileTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final String message;
  final bool error;

  const _MessageCard({required this.message, this.error = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final foreground = error
        ? theme.colorScheme.error
        : theme.colorScheme.primary;

    final background = error
        ? theme.colorScheme.errorContainer
        : theme.colorScheme.secondaryContainer;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            error
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: foreground,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: TextStyle(color: foreground)),
          ),
        ],
      ),
    );
  }
}
