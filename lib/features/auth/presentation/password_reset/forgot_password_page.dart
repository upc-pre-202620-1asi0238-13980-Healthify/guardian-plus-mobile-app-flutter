import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/features/auth/presentation/auth_message_localizer.dart';
import 'package:guardian_plus_app/features/auth/presentation/common/auth_components.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/forgot_password_view_model.dart';
import 'package:guardian_plus_app/features/auth/presentation/password_reset/reset_password_page.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final ForgotPasswordViewModel viewModel;

  final emailController = TextEditingController();

  @override
  void initState() {
    super.initState();

    viewModel = getIt<ForgotPasswordViewModel>();
  }

  @override
  void dispose() {
    emailController.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final sent = await viewModel.requestReset(emailController.text);

    if (!mounted || !sent) {
      return;
    }

    // The email carries the token; the next screen is where the user
    // types it with the new password
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ResetPasswordPage()));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final state = viewModel.state;
        final errorMessage = state.errorMessage;

        return AuthLayout(
          headerTitle: context.l10n.forgotHeaderTitle,
          headerSubtitle: context.l10n.forgotHeaderSubtitle,
          children: [
            AuthSheetTitle(
              title: context.l10n.forgotTitle,
              subtitle: context.l10n.forgotSubtitle,
            ),
            const SizedBox(height: 24),
            AuthTextField(
              label: context.l10n.authEmail,
              controller: emailController,
              placeholder: context.l10n.authEmailHint,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onChanged: (_) => viewModel.clearError(),
              onSubmitted: _send,
            ),
            AuthErrorMessage(
              message: errorMessage == null
                  ? null
                  : localizeAuthMessage(context, errorMessage),
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              text: context.l10n.forgotSubmit,
              isLoading: state.isLoading,
              onPressed: _send,
            ),
            const SizedBox(height: 16),
            BackToLoginLink(onPressed: () => Navigator.of(context).pop()),
          ],
        );
      },
    );
  }
}
