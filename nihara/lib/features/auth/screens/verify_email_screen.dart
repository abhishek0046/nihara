import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/nihara_button.dart';
import '../../../core/services/auth_service.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});
  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  bool _isResending = false;
  bool _resent = false;

  Future<void> _resendEmail() async {
    setState(() {
      _isResending = true;
      _resent = false;
    });

    try {
      await AuthService.resendVerificationEmail(widget.email);
      setState(() {
        _resent = true;
        _isResending = false;
      });
    } catch (_) {
      setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePaddingMobile,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── Mail Icon ──────────────────────
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.blushRoseLight,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.mail_outline_rounded,
                      size: 40,
                      color: AppColors.blushRose,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  Text('Verify your email', style: AppTypography.displaySmall),
                  const SizedBox(height: AppSpacing.sm),

                  Text(
                    'We sent a verification link to',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    widget.email,
                    style: AppTypography.labelLarge,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    'Click the link in your email to verify your account. '
                    'Check your spam folder if you don\'t see it.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── Resend Button ──────────────────
                  if (_resent)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                      ),
                      child: Text(
                        'Verification email resent!',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.success,
                        ),
                      ),
                    )
                  else
                    NiharaButton(
                      label: 'RESEND EMAIL',
                      variant: NiharaButtonVariant.secondary,
                      onPressed: _isResending ? null : _resendEmail,
                      isLoading: _isResending,
                    ),

                  const SizedBox(height: AppSpacing.md),

                  // ── Back to Login ──────────────────
                  NiharaButton(
                    label: 'BACK TO LOGIN',
                    variant: NiharaButtonVariant.text,
                    onPressed: () => context.go('/login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
