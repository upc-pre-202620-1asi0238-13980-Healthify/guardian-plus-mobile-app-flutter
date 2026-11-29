import 'package:flutter/material.dart';
import 'package:guardian_plus_app/core/service_locator.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/features/auth/domain/otp_purpose.dart';
import 'package:guardian_plus_app/features/auth/presentation/auth_message_localizer.dart';
import 'package:guardian_plus_app/features/auth/presentation/common/auth_components.dart';
import 'package:guardian_plus_app/features/auth/presentation/otp/otp_verification_state.dart';
import 'package:guardian_plus_app/features/auth/presentation/otp/otp_verification_view_model.dart';
import 'package:guardian_plus_app/features/profile/presentation/start/session_start_page.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

/// Prototype's OTP screen, used for both codes IAM emails: the one that
/// verifies a new account's email and the second factor of a sign-in.
class OtpVerificationPage extends StatefulWidget {
  final String userAccountId;
  final String email;
  final OtpPurpose purpose;

  const OtpVerificationPage({
    super.key,
    required this.userAccountId,
    required this.email,
    required this.purpose,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  late final OtpVerificationViewModel viewModel;

  final TextEditingController codeController = TextEditingController();

  @override
  void initState() {
    super.initState();

    viewModel = getIt<OtpVerificationViewModel>();
  }

  @override
  void dispose() {
    codeController.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final verified = await viewModel.verify(
      userAccountId: widget.userAccountId,
      purpose: widget.purpose,
    );

    if (!mounted) {
      return;
    }

    if (!verified) {
      codeController.clear();
      return;
    }

    switch (widget.purpose) {
      // The second factor completes the sign-in
      case OtpPurpose.login:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const SessionStartPage()),
          (_) => false,
        );

      // Verifying the email ends the flow back on the login
      case OtpPurpose.emailVerification:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.authAccountVerified)),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _resend() async {
    await viewModel.resend(
      userAccountId: widget.userAccountId,
      purpose: widget.purpose,
    );

    codeController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final state = viewModel.state;

        final actionMessage = state.actionMessage;

        if (actionMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }

            ScaffoldMessenger.of(this.context).showSnackBar(
              SnackBar(
                content: Text(localizeAuthMessage(this.context, actionMessage)),
              ),
            );

            viewModel.clearActionMessage();
          });
        }

        final errorMessage = state.errorMessage;

        return AuthLayout(
          headerTitle: context.l10n.otpHeaderTitle,
          headerSubtitle: context.l10n.otpHeaderSubtitle,
          children: [
            AuthSheetTitle(
              title: context.l10n.otpTitle,
              subtitle: context.l10n.otpCodeSentPrefix,
              highlight: maskEmail(widget.email),
              onBack: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 28),
            OtpCodeBoxes(
              controller: codeController,
              onChanged: viewModel.onCodeChanged,
              onDone: () {
                if (state.isComplete && !state.isLoading) {
                  _verify();
                }
              },
            ),
            const SizedBox(height: 12),
            AuthErrorMessage(
              message: errorMessage == null
                  ? null
                  : localizeAuthMessage(context, errorMessage),
            ),
            const SizedBox(height: 24),
            AuthPrimaryButton(
              text: context.l10n.otpVerifyCode,
              isLoading: state.isLoading,
              enabled: state.isComplete,
              icon: Icons.verified_user_outlined,
              onPressed: _verify,
            ),
            const SizedBox(height: 20),
            _ResendRow(state: state, onResend: _resend),
            const SizedBox(height: 28),
            const _ExpiryNotice(),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

class _ResendRow extends StatelessWidget {
  final OtpVerificationState state;
  final VoidCallback onResend;

  const _ResendRow({required this.state, required this.onResend});

  @override
  Widget build(BuildContext context) {
    if (state.resendAvailableInSec > 0) {
      return Text.rich(
        TextSpan(
          text: context.l10n.otpResendCodeIn,
          children: [
            TextSpan(
              text: state.resendCountdown,
              style: const TextStyle(
                fontFamily: AppFonts.mono,
                fontFamilyFallback: AppFonts.monoFallback,
                fontWeight: FontWeight.w600,
                color: AuthColors.textPrimary,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, color: AuthColors.textMuted),
      );
    }

    return Center(
      child: TextButton(
        onPressed: state.canResend ? onResend : null,
        style: TextButton.styleFrom(
          foregroundColor: AuthColors.brandGreen,
          disabledForegroundColor: AuthColors.textMuted,
        ),
        child: Text(
          context.l10n.otpResendCode,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ExpiryNotice extends StatelessWidget {
  const _ExpiryNotice();

  @override
  Widget build(BuildContext context) {
    final time = context.l10n.otpExpiryTime;
    final notice = context.l10n.otpExpiry(time);
    final timeStart = notice.indexOf(time);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AuthColors.fieldBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: AuthColors.brandGreen,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              timeStart < 0
                  ? TextSpan(text: notice)
                  : TextSpan(
                      children: [
                        TextSpan(text: notice.substring(0, timeStart)),
                        TextSpan(
                          text: time,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AuthColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: notice.substring(timeStart + time.length),
                        ),
                      ],
                    ),
              style: const TextStyle(
                fontSize: 13,
                height: 19 / 13,
                color: AuthColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
