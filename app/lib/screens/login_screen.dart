import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../services/auth_api_service.dart';
import '../widgets/quickserve_logo.dart';

const _resendCooldownSeconds = 30;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobileController = TextEditingController();
  final _otpController = TextEditingController();

  bool _otpSent = false;
  bool _loading = false;
  String? _error;

  Timer? _resendTimer;
  int _resendSeconds = 0;

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = _resendCooldownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_resendSeconds <= 1) {
        t.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  // ── Step 1: Send OTP ──────────────────────────────────────────────────────
  Future<void> _requestOtp() async {
    final mobile = _mobileController.text.trim();
    if (mobile.length != 10) {
      setState(() => _error = 'Enter a valid 10-digit mobile number');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await AuthApiService.requestOtp(mobile);
      setState(() {
        _otpSent = true;
        _loading = false;
      });
      _startResendCooldown();
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Code sent to +91 $mobile')));
      }
    } catch (e) {
      setState(() {
        _error = friendlyMessage(e);
        _loading = false;
      });
    }
  }

  // ── Step 2: Verify OTP → saves token → goes to home ──────────────────────
  Future<void> _verifyOtp() async {
    final mobile = _mobileController.text.trim();
    final otp = _otpController.text.trim();

    if (otp.length != 6) {
      setState(() => _error = 'Enter the 6-digit OTP');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // verifyOtp internally calls AuthService.saveTokens()
      await AuthApiService.verifyOtp(mobileNumber: mobile, otp: otp);

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      setState(() {
        _error = friendlyMessage(e);
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _mobileController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _backToMobileStep() {
    _resendTimer?.cancel();
    setState(() {
      _otpSent = false;
      _otpController.clear();
      _error = null;
      _resendSeconds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_otpSent,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _otpSent) _backToMobileStep();
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              const SizedBox(height: AppSpacing.xxxl),

              // ── Brand mark ───────────────────────────────────────────────
              const QuickServeWordmark(markSize: 34),

              const SizedBox(height: AppSpacing.xxxl),

              Text(_otpSent ? 'Verify your\nnumber' : 'Welcome 👋', style: AppText.display),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _otpSent
                    ? 'Enter the 6-digit code we sent to +91 ${_mobileController.text.trim()}'
                    : 'Login or sign up with your mobile number to book trusted home services.',
                style: AppText.bodyMuted.copyWith(fontSize: 15),
              ),

              const SizedBox(height: AppSpacing.xxxl),

              // ── Mobile field ─────────────────────────────────────────────
              TextField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                enabled: !_otpSent,
                style: AppText.title,
                autofillHints: const [AutofillHints.telephoneNumber],
                textInputAction: TextInputAction.done,
                onChanged: (_) => _clearError(),
                onSubmitted: (_) => _requestOtp(),
                decoration: InputDecoration(labelText: 'Mobile number', prefixText: '+91   ', prefixStyle: AppText.title, counterText: ''),
              ),

              // ── OTP field (shown after OTP is sent) ──────────────────────
              if (_otpSent) ...[
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  autofocus: true,
                  style: AppText.title.copyWith(letterSpacing: 8),
                  autofillHints: const [AutofillHints.oneTimeCode],
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => _clearError(),
                  onSubmitted: (_) => _verifyOtp(),
                  decoration: const InputDecoration(labelText: 'Enter OTP', counterText: ''),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(onPressed: _backToMobileStep, child: const Text('Change number')),
                    _resendSeconds > 0
                        ? Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                            child: Text('Resend in ${_resendSeconds}s', style: AppText.caption),
                          )
                        : TextButton(onPressed: _loading ? null : _requestOtp, child: const Text('Resend OTP')),
                  ],
                ),
              ],

              // ── Error ────────────────────────────────────────────────────
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(color: AppColors.dangerSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(_error!, style: AppText.caption.copyWith(color: AppColors.danger)),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xxl),

              // ── Button ───────────────────────────────────────────────────
              ElevatedButton(
                onPressed: _loading ? null : (_otpSent ? _verifyOtp : _requestOtp),
                child: _loading
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4))
                    : Text(_otpSent ? 'Verify & continue' : 'Send OTP'),
              ),

              const SizedBox(height: AppSpacing.xl),
              Center(
                child: Text(
                  'By continuing you agree to our Terms & Privacy Policy',
                  textAlign: TextAlign.center,
                  style: AppText.caption.copyWith(color: AppColors.ink300),
                ),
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
