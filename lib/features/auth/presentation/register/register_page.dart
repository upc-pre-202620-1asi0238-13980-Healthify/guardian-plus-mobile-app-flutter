import 'package:flutter/material.dart';
import 'package:guardian_plus_app/features/auth/domain/otp_purpose.dart';
import 'package:guardian_plus_app/features/auth/presentation/auth_message_localizer.dart';
import 'package:guardian_plus_app/features/auth/presentation/common/auth_components.dart';
import 'package:guardian_plus_app/features/auth/presentation/otp/otp_verification_page.dart';
import 'package:guardian_plus_app/features/auth/presentation/register/register_viewmodel.dart';
import 'package:guardian_plus_app/features/profile/presentation/start/session_start_page.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

class RegisterPage extends StatefulWidget {
  final RegisterViewmodel viewModel;

  const RegisterPage({super.key, required this.viewModel});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final fullNameController = TextEditingController();

  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  final confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    widget.viewModel.dispose();

    super.dispose();
  }

  Future<void> _register() async {
    final navigation = await widget.viewModel.register(
      fullName: fullNameController.text,
      email: emailController.text,
      password: passwordController.text,
      confirmPassword: confirmPasswordController.text,
    );

    if (!mounted || navigation == null) {
      return;
    }

    passwordController.clear();
    confirmPasswordController.clear();

    // Back from the verification returns to the login, the account
    // already exists
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => OtpVerificationPage(
          userAccountId: navigation.userAccountId,
          email: navigation.email,
          purpose: OtpPurpose.emailVerification,
        ),
      ),
    );
  }

  Future<void> _signUpWithGoogle() async {
    final signedIn = await widget.viewModel.signUpWithGoogle();

    if (!mounted || !signedIn) {
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SessionStartPage()),
      (_) => false,
    );
  }

  void _onFieldChanged(String _) => widget.viewModel.clearError();

  // Back to the login, e.g. to drop the sign-up or to use another account
  void _backToLogin() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;
        final errorMessage = state.errorMessage;

        return AuthLayout(
          headerTitle: context.l10n.registerHeaderTitle,
          headerSubtitle: context.l10n.registerHeaderSubtitle,
          children: [
            AuthSheetTitle(
              title: context.l10n.authCreateAccount,
              subtitle: context.l10n.registerRoleSubtitle,
              onBack: _backToLogin,
            ),
            const SizedBox(height: 24),
            AuthTextField(
              label: context.l10n.registerFullName,
              controller: fullNameController,
              placeholder: context.l10n.registerFullNameHint,
              textCapitalization: TextCapitalization.words,
              onChanged: _onFieldChanged,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: context.l10n.authEmail,
              controller: emailController,
              placeholder: context.l10n.authEmailHint,
              keyboardType: TextInputType.emailAddress,
              onChanged: _onFieldChanged,
            ),
            const SizedBox(height: 16),
            AuthPasswordField(
              label: context.l10n.authPassword,
              controller: passwordController,
              placeholder: context.l10n.registerPasswordHint,
              isHidden: state.isPasswordHidden,
              onToggleVisibility: widget.viewModel.togglePasswordVisibility,
              onChanged: _onFieldChanged,
            ),
            const SizedBox(height: 16),
            AuthPasswordField(
              label: context.l10n.registerConfirmPassword,
              controller: confirmPasswordController,
              placeholder: context.l10n.registerConfirmPasswordHint,
              isHidden: state.isPasswordHidden,
              onToggleVisibility: widget.viewModel.togglePasswordVisibility,
              textInputAction: TextInputAction.done,
              onChanged: _onFieldChanged,
              onSubmitted: _register,
            ),
            AuthErrorMessage(
              message: errorMessage == null
                  ? null
                  : localizeAuthMessage(context, errorMessage),
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              text: context.l10n.registerSubmit,
              isLoading: state.isLoading,
              onPressed: _register,
            ),
            const SizedBox(height: 24),
            AuthDivider(text: context.l10n.registerDivider),
            const SizedBox(height: 24),
            GoogleButton(
              text: context.l10n.registerWithGoogle,
              enabled: !state.isLoading,
              onPressed: _signUpWithGoogle,
            ),
            const SizedBox(height: 32),
            Center(
              child: GestureDetector(
                onTap: _backToLogin,
                child: Text.rich(
                  TextSpan(
                    text: context.l10n.registerHaveAccount,
                    children: [
                      TextSpan(
                        text: context.l10n.authLogin,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AuthColors.brandGreen,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(
                    fontSize: 15,
                    color: AuthColors.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const AuthTermsText(),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}
