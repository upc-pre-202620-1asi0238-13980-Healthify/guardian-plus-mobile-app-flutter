import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:guardian_plus_app/core/theme.dart';
import 'package:guardian_plus_app/l10n/l10n.dart';

/// Code length of the verification and OTP emails IAM sends.
const authCodeLength = 6;

/// IAM's minimum for a new password.
const minPasswordLength = 8;

/// Colors of the prototype's auth screens.
abstract final class AuthColors {
  static const header = GuardianColors.primary;
  static const brandGreen = Color(0xFF2F6A57);
  static const sheet = Color(0xFFF7F9F8);
  static const fieldBorder = Color(0xFFE3E8E5);
  static const textPrimary = Color(0xFF1E2C27);
  static const textMuted = Color(0xFF6C7B75);
  static const labelCaps = Color(0xFF5A6B64);
  static const neutralMuted = GuardianColors.neutralMuted;
}

bool isValidEmail(String value) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
}

/// Hides most of the local part, as the OTP screen shows where the code
/// went: maria@correo.com → ma••••@correo.com.
String maskEmail(String email) {
  final at = email.indexOf('@');

  if (at <= 0) {
    return email;
  }

  final visible = email.substring(0, at > 2 ? 2 : 1);

  return '$visible••••${email.substring(at)}';
}

/// Layout of the prototype's auth screens: the green header with the brand,
/// a headline and a tagline, and the off-white sheet that rises over it with
/// the form.
class AuthLayout extends StatelessWidget {
  final String headerTitle;
  final String headerSubtitle;
  final List<Widget> children;

  const AuthLayout({
    super.key,
    required this.headerTitle,
    required this.headerSubtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthColors.sheet,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _AuthHeader(title: headerTitle, subtitle: headerSubtitle),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AuthColors.sheet,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AuthColors.fieldBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _AuthHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AuthColors.header,
      child: ClipRect(
        child: Stack(
          children: [
            // Faint card outlines of the prototype behind the text
            Positioned(
              top: -12,
              right: -48,
              child: _decorCard(
                width: 130,
                height: 130,
                radius: 24,
                angle: 18,
                fill: Colors.white.withValues(alpha: 0.06),
              ),
            ),
            Positioned(
              top: 40,
              right: -80,
              child: _decorCard(
                width: 170,
                height: 170,
                radius: 28,
                angle: 18,
                border: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              top: 8,
              left: -70,
              child: _decorCard(
                width: 120,
                height: 260,
                radius: 24,
                angle: -8,
                border: Colors.white.withValues(alpha: 0.06),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 40, 32, 72),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.verified_user_outlined,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.authHealthPlatform,
                              style: TextStyle(
                                fontFamily: AppFonts.mono,
                                fontFamilyFallback: AppFonts.monoFallback,
                                fontSize: 11,
                                letterSpacing: 2,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            const Text(
                              'Guardian+',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 40,
                        height: 44 / 40,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _decorCard({
    required double width,
    required double height,
    required double radius,
    required double angle,
    Color? fill,
    Color? border,
  }) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
          border: border == null ? null : Border.all(color: border),
        ),
      ),
    );
  }
}

/// Title and subtitle at the top of the sheet. [highlight] follows the
/// subtitle in a stronger tone (the masked email on the OTP screen), and
/// [onBack] adds the small back button beside the title.
class AuthSheetTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? highlight;
  final VoidCallback? onBack;

  const AuthSheetTitle({
    super.key,
    required this.title,
    required this.subtitle,
    this.highlight,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack != null) ...[
          Material(
            color: AuthColors.neutralMuted,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onBack,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.chevron_left,
                  size: 22,
                  color: AuthColors.textPrimary,
                  semanticLabel: context.l10n.authBack,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AuthColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  text: subtitle,
                  children: [
                    if (highlight != null)
                      TextSpan(
                        text: ' $highlight',
                        style: const TextStyle(
                          color: AuthColors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 15,
                  height: 21 / 15,
                  color: AuthColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AuthFieldLabel extends StatelessWidget {
  final String text;

  const AuthFieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        letterSpacing: 1,
        fontWeight: FontWeight.w500,
        color: AuthColors.labelCaps,
      ),
    );
  }
}

class AuthTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String placeholder;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.placeholder,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFieldLabel(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          onChanged: onChanged,
          onSubmitted: (_) => onSubmitted?.call(),
          style: const TextStyle(color: AuthColors.textPrimary),
          cursorColor: AuthColors.brandGreen,
          decoration: authInputDecoration(placeholder),
        ),
      ],
    );
  }
}

class AuthPasswordField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String placeholder;
  final bool isHidden;
  final VoidCallback onToggleVisibility;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  const AuthPasswordField({
    super.key,
    required this.label,
    required this.controller,
    required this.placeholder,
    required this.isHidden,
    required this.onToggleVisibility,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFieldLabel(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isHidden,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: (_) => onSubmitted?.call(),
          style: const TextStyle(color: AuthColors.textPrimary),
          cursorColor: AuthColors.brandGreen,
          decoration: authInputDecoration(placeholder).copyWith(
            suffixIcon: IconButton(
              onPressed: onToggleVisibility,
              tooltip: isHidden
                  ? context.l10n.authShowPassword
                  : context.l10n.authHidePassword,
              icon: Icon(
                isHidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AuthColors.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

InputDecoration authInputDecoration(String placeholder) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AuthColors.fieldBorder),
  );

  return InputDecoration(
    hintText: placeholder,
    hintStyle: const TextStyle(color: AuthColors.textMuted),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: const BorderSide(color: AuthColors.brandGreen),
    ),
  );
}

/// One box per digit of the code; anything that is not a digit is ignored.
class OtpCodeBoxes extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onDone;

  const OtpCodeBoxes({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onDone,
  });

  @override
  State<OtpCodeBoxes> createState() => _OtpCodeBoxesState();
}

class _OtpCodeBoxesState extends State<OtpCodeBoxes> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_refresh);
    widget.controller.addListener(_refresh);
  }

  @override
  void didUpdateWidget(OtpCodeBoxes oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focusNode.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final value = widget.controller.text;

    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Stack(
        children: [
          // The digits are drawn in the boxes, so the field itself is
          // invisible but still owns the keyboard
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(authCodeLength),
                ],
                onChanged: widget.onChanged,
                onSubmitted: (_) => widget.onDone(),
              ),
            ),
          ),
          Row(
            children: [
              for (var index = 0; index < authCodeLength; index++) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(child: _box(value, index)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _box(String value, int index) {
    final digit = index < value.length ? value[index] : '';

    // The box the next digit goes into stands out while typing
    final isCurrent =
        _focusNode.hasFocus &&
        index == math.min(value.length, authCodeLength - 1);

    return Container(
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: 1.5,
          color: isCurrent ? AuthColors.brandGreen : AuthColors.fieldBorder,
        ),
      ),
      child: Text(
        digit,
        style: const TextStyle(
          fontFamily: AppFonts.mono,
          fontFamilyFallback: AppFonts.monoFallback,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AuthColors.textPrimary,
        ),
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final bool enabled;
  final IconData? icon;
  final VoidCallback onPressed;

  const AuthPrimaryButton({
    super.key,
    required this.text,
    required this.isLoading,
    required this.onPressed,
    this.enabled = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: enabled && !isLoading ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: AuthColors.brandGreen,
          foregroundColor: Colors.white,
          // While loading it stays almost solid; an incomplete form fades it
          // as in the prototype
          disabledBackgroundColor: AuthColors.brandGreen.withValues(
            alpha: isLoading ? 0.7 : 0.4,
          ),
          disabledForegroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Why the last attempt was rejected, right above the main button.
class AuthErrorMessage extends StatelessWidget {
  final String? message;

  const AuthErrorMessage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final message = this.message;

    if (message == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }
}

/// Divider with a caption in the middle, such as "o regístrate con".
class AuthDivider extends StatelessWidget {
  final String text;

  const AuthDivider({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AuthColors.fieldBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: AppFonts.mono,
              fontFamilyFallback: AppFonts.monoFallback,
              fontSize: 12,
              color: AuthColors.textMuted,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AuthColors.fieldBorder)),
      ],
    );
  }
}

class GoogleButton extends StatelessWidget {
  final String text;
  final bool enabled;
  final VoidCallback onPressed;

  const GoogleButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AuthColors.textPrimary,
          side: const BorderSide(color: AuthColors.fieldBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GoogleLogo(size: 20),
            const SizedBox(width: 12),
            Text(text, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _GoogleLogoPainter());
  }
}

class _GoogleLogoPainter extends CustomPainter {
  static const double _deg = math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.22;

    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawArc(
      rect,
      -140 * _deg,
      100 * _deg,
      false,
      arc(const Color(0xFFEA4335)),
    );
    canvas.drawArc(
      rect,
      140 * _deg,
      80 * _deg,
      false,
      arc(const Color(0xFFFBBC05)),
    );
    canvas.drawArc(
      rect,
      45 * _deg,
      95 * _deg,
      false,
      arc(const Color(0xFF34A853)),
    );
    canvas.drawArc(rect, 0, 45 * _deg, false, arc(const Color(0xFF4285F4)));

    canvas.drawRect(
      Rect.fromLTRB(
        size.width / 2,
        size.height / 2 - stroke / 2,
        size.width,
        size.height / 2 + stroke / 2,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AuthTermsText extends StatelessWidget {
  const AuthTermsText({super.key});

  @override
  Widget build(BuildContext context) {
    const link = TextStyle(color: AuthColors.brandGreen);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: context.l10n.authTermsPrefix),
          TextSpan(text: context.l10n.authTermsOfUse, style: link),
          TextSpan(text: context.l10n.authTermsAnd),
          TextSpan(text: context.l10n.authPrivacyPolicy, style: link),
        ],
      ),
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: AppFonts.mono,
        fontFamilyFallback: AppFonts.monoFallback,
        fontSize: 11,
        height: 16 / 11,
        color: AuthColors.textMuted,
      ),
    );
  }
}

/// "< Volver a iniciar sesión", centered under the main button.
class BackToLoginLink extends StatelessWidget {
  final VoidCallback onPressed;

  const BackToLoginLink({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: AuthColors.textMuted),
        icon: const Icon(Icons.chevron_left, size: 18),
        label: Text(
          context.l10n.authBackToLogin,
          style: const TextStyle(fontSize: 15),
        ),
      ),
    );
  }
}
