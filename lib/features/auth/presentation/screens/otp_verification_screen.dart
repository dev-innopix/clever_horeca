import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../routes/app_router.dart';
import '../../domain/entities/auth_method.dart';
import '../providers/auth_provider.dart';
import '../widgets/otp_input_field.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final GlobalKey<OtpInputFieldState> _otpFieldKey =
      GlobalKey<OtpInputFieldState>();
  String _enteredOtp = '';
  String? _statusMessage;

  Future<void> _handleVerify(AuthProvider auth, [String? explicitCode]) async {
    final code = explicitCode ?? _enteredOtp;
    if (code.length < 6 || auth.isBusy) return;

    FocusScope.of(context).unfocus();
    setState(() => _statusMessage = null);

    final success = await auth.verifyOtp(code);
    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (route) => false,
      );
    }
  }

  Future<void> _handleResend(AuthProvider auth) async {
    if (!auth.canResend || auth.isBusy) return;

    setState(() => _statusMessage = null);
    final success = await auth.resendOtp();
    if (!mounted) return;

    if (success) {
      if (auth.isAuthenticated) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.home,
          (route) => false,
        );
        return;
      }

      _otpFieldKey.currentState?.clear();
      setState(() {
        _enteredOtp = '';
        _statusMessage = 'A new verification code has been sent.';
      });
    }
  }

  void _handleChangeDestination(AuthProvider auth) {
    auth.cancelChallenge();
    Navigator.of(context).pop();
  }

  String _formatCountdown(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final auth = context.watch<AuthProvider>();
    final challenge = auth.pendingChallenge;

    // Auto-redirect if Firebase Phone Auth completes automatically via SMS retriever
    if (auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.home,
          (route) => false,
        );
      });
    }

    if (challenge == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isEmail = challenge.method == AuthMethod.email;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 600;

    return PopScope(
      canPop: !auth.isBusy,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          auth.cancelChallenge();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(LucideIcons.chevronLeft, size: 26),
            tooltip: isEmail ? 'Change email address' : 'Change mobile number',
            onPressed: auth.isBusy ? null : () => _handleChangeDestination(auth),
          ),
        ),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 24,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Container(
                    padding: isWide
                        ? const EdgeInsets.all(36)
                        : const EdgeInsets.symmetric(vertical: 8),
                    decoration: isWide
                        ? BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                              color: colorScheme.outline.withValues(alpha: 0.6),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 32,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          )
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(
                          child: AppLogo(size: 54, showText: false),
                        ),
                        const SizedBox(height: 24),

                        Text(
                          'Verify Code',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 10),

                        Text(
                          isEmail
                              ? "We've sent a 6-digit verification code to your email:"
                              : "We've sent a 6-digit SMS verification code to:",
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Center(
                          child: Container(
                            padding: const EdgeInsets.only(
                              left: 14,
                              right: 6,
                              top: 6,
                              bottom: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: colorScheme.outline),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isEmail
                                      ? LucideIcons.mail
                                      : LucideIcons.smartphone,
                                  size: 15,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    challenge.destination,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                IconButton(
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  padding: EdgeInsets.zero,
                                  icon: Icon(
                                    LucideIcons.pencil,
                                    size: 14,
                                    color: colorScheme.primary,
                                  ),
                                  tooltip: isEmail
                                      ? 'Change email address'
                                      : 'Change mobile number',
                                  onPressed: auth.isBusy
                                      ? null
                                      : () => _handleChangeDestination(auth),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (_statusMessage != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: theme.brightness == Brightness.dark
                                  ? AppColors.successDark
                                  : AppColors.successLight,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  LucideIcons.checkCircle2,
                                  size: 16,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    _statusMessage!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 32),

                        OtpInputField(
                          key: _otpFieldKey,
                          length: 6,
                          hasError: auth.errorMessage != null,
                          enabled: !auth.isVerifyingOtp && !auth.isResendingOtp,
                          onChanged: (value) {
                            setState(() => _enteredOtp = value);
                            auth.clearError();
                          },
                          onCompleted: (otp) => _handleVerify(auth, otp),
                        ),

                        if (auth.errorMessage != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  LucideIcons.alertCircle,
                                  size: 16,
                                  color: colorScheme.error,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    auth.errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onErrorContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 28),

                        AppButton(
                          text: 'Verify OTP',
                          icon: LucideIcons.checkCircle2,
                          isLoading: auth.isVerifyingOtp,
                          onPressed: _enteredOtp.length == 6 && !auth.isResendingOtp
                              ? () => _handleVerify(auth)
                              : null,
                        ),

                        const SizedBox(height: 24),

                        Center(
                          child: auth.isResendingOtp
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Sending new code...',
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                              : auth.resendCooldownSeconds > 0
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.clock,
                                          size: 15,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Resend OTP in ',
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          _formatCountdown(
                                            auth.resendCooldownSeconds,
                                          ),
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    )
                                  : TextButton.icon(
                                      onPressed: () => _handleResend(auth),
                                      icon: Icon(
                                        LucideIcons.refreshCw,
                                        size: 15,
                                        color: colorScheme.primary,
                                      ),
                                      label: Text(
                                        'Resend OTP',
                                        style: theme.textTheme.labelLarge?.copyWith(
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                    ),
                        ),

                        const SizedBox(height: 12),

                        Center(
                          child: TextButton.icon(
                            onPressed: auth.isBusy
                                ? null
                                : () => _handleChangeDestination(auth),
                            icon: Icon(
                              LucideIcons.arrowLeft,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            label: Text(
                              isEmail
                                  ? 'Change email address'
                                  : 'Change mobile number',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
