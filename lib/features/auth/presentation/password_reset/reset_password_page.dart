import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/auth/presentation/auth_message_localizer.dart';
import 'package:guardian_plus_app/features/auth/presentation/common/auth_components.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/reset_password_view_model.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

/// Sets the new password with the token of the recovery email,
/// which IAM consumes on use.
class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late final ResetPasswordViewModel viewModel;

  final tokenController = TextEditingController();

  final newPasswordController = TextEditingController();

  final confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();

    viewModel = getIt<ResetPasswordViewModel>();
  }

  @override
  void dispose() {
    tokenController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    final done = await viewModel.reset(
      token: tokenController.text,
      newPassword: newPasswordController.text,
      confirmPassword: confirmPasswordController.text,
    );

    if (!mounted || !done) {
      return;
    }

    newPasswordController.clear();
    confirmPasswordController.clear();

    // Resetting the password ends the flow back on the login
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.resetDone)));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _onFieldChanged(String _) => viewModel.clearError();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final state = viewModel.state;
        final errorMessage = state.errorMessage;

        return AuthLayout(
          headerTitle: context.l10n.resetHeaderTitle,
          headerSubtitle: context.l10n.resetHeaderSubtitle,
          children: [
            AuthSheetTitle(
              title: context.l10n.resetTitle,
              subtitle: context.l10n.resetSubtitle,
              onBack: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 24),
            AuthTextField(
              label: context.l10n.resetCodeLabel,
              controller: tokenController,
              placeholder: context.l10n.resetCodeHint,
              keyboardType: TextInputType.number,
              onChanged: _onFieldChanged,
            ),
            const SizedBox(height: 16),
            AuthPasswordField(
              label: context.l10n.authPassword,
              controller: newPasswordController,
              placeholder: context.l10n.registerPasswordHint,
              isHidden: state.isPasswordHidden,
              onToggleVisibility: viewModel.togglePasswordVisibility,
              onChanged: _onFieldChanged,
            ),
            const SizedBox(height: 16),
            AuthPasswordField(
              label: context.l10n.registerConfirmPassword,
              controller: confirmPasswordController,
              placeholder: context.l10n.registerConfirmPasswordHint,
              isHidden: state.isPasswordHidden,
              onToggleVisibility: viewModel.togglePasswordVisibility,
              textInputAction: TextInputAction.done,
              onChanged: _onFieldChanged,
              onSubmitted: _reset,
            ),
            AuthErrorMessage(
              message: errorMessage == null
                  ? null
                  : localizeAuthMessage(context, errorMessage),
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              text: context.l10n.resetSubmit,
              isLoading: state.isLoading,
              onPressed: _reset,
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
