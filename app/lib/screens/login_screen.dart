import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../services/auth_api_service.dart';
import '../widgets/app_feedback.dart';
import '../widgets/panel.dart';
import '../widgets/quickserve_logo.dart';

const _resendCooldownSeconds = 30;

/// Sign in with a mobile number and the code sent to it.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobile = TextEditingController();
  final _otp = TextEditingController();

  bool _otpSent = false;

  /// Where the code went. The field can be edited while it is on its way.
  String _sentTo = '';
  bool _loading = false;
  String? _error;
  Timer? _resendTimer;
  int _resendSeconds = 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _mobile.dispose();
    _otp.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    _resendSeconds = _resendCooldownSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _resendSeconds--);
      if (_resendSeconds <= 0) t.cancel();
    });
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  /// Runs one request at a time and shows what went wrong. True when it worked.
  Future<bool> _run(Future<void> Function() request) async {
    if (_loading) return false;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await request();
      if (mounted) setState(() => _loading = false);
      return mounted;
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = friendlyMessage(e);
          _loading = false;
        });
      }
      return false;
    }
  }

  Future<void> _requestOtp() async {
    final again = _otpSent;
    final mobile = again ? _sentTo : _mobile.text;
    if (mobile.length != 10) {
      setState(() => _error = 'Enter all 10 digits of your mobile number');
      return;
    }
    if (!await _run(() => AuthApiService.requestOtp(mobile)) || !mounted) return;
    setState(() {
      _otpSent = true;
      _sentTo = mobile;
      _otp.clear();
      _startResendCooldown();
    });
    if (again) showMessage(context, 'Sent a new code');
  }

  Future<void> _verifyOtp() async {
    if (_otp.text.length != 6) {
      setState(() => _error = 'Enter all 6 digits of the code');
      return;
    }
    final ok = await _run(() => AuthApiService.verifyOtp(mobileNumber: _sentTo, otp: _otp.text));
    if (ok && mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  void _changeNumber() {
    _resendTimer?.cancel();
    setState(() {
      _otpSent = false;
      _otp.clear();
      _error = null;
      _resendSeconds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_otpSent,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_loading) _changeNumber();
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: SingleChildScrollView(
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Panel(
                    color: AppColors.petrol,
                    padding: EdgeInsets.fromLTRB(AppSpacing.lg, MediaQuery.paddingOf(context).top + AppSpacing.xl, AppSpacing.lg, AppSpacing.xxl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const QuickServeWordmark(markSize: 32),
                        const SizedBox(height: 56),
                        Text(_otpSent ? 'Enter the code' : 'Sign in', style: AppText.display.copyWith(color: AppColors.surface)),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _otpSent ? 'We sent 6 digits to +91 $_sentTo.' : 'We will text you a code. New here? The same steps make your account.',
                          style: AppText.body.copyWith(color: AppColors.onPetrolSoft),
                        ),
                      ],
                    ),
                  ),
                  Panel(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!_otpSent)
                          TextField(
                            controller: _mobile,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [_MobileFormatter()],
                            style: AppText.h2,
                            autofillHints: const [AutofillHints.telephoneNumberNational],
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => _clearError(),
                            onSubmitted: (_) => _requestOtp(),
                            decoration: InputDecoration(labelText: 'Mobile number', prefixText: '+91  ', prefixStyle: AppText.h2, errorText: _error),
                          )
                        else
                          TextField(
                            controller: _otp,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                            autofocus: true,
                            style: AppText.figures(24).copyWith(letterSpacing: 8),
                            autofillHints: const [AutofillHints.oneTimeCode],
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => _clearError(),
                            onSubmitted: (_) => _verifyOtp(),
                            decoration: InputDecoration(labelText: '6-digit code', errorText: _error),
                          ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton(
                          onPressed: _loading ? null : (_otpSent ? _verifyOtp : _requestOtp),
                          child: _loading
                              ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                              : Text(_otpSent ? 'Sign in' : 'Send code'),
                        ),
                        if (_otpSent) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Lines the words up with the edges of the button above.
                              Transform.translate(
                                offset: const Offset(-AppSpacing.sm, 0),
                                child: TextButton(onPressed: _loading ? null : _changeNumber, child: const Text('Change number')),
                              ),
                              Transform.translate(
                                offset: const Offset(AppSpacing.sm, 0),
                                child: TextButton(
                                  onPressed: _loading || _resendSeconds > 0 ? null : _requestOtp,
                                  child: Text(_resendSeconds > 0 ? 'Send again in $_resendSeconds s' : 'Send again'),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xxl),
                        Text('By signing in you agree to the Terms and the Privacy Policy.', style: AppText.caption),
                      ],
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

/// Keeps the last ten digits, so a pasted or autofilled "+91 98765 43210" works.
class _MobileFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits == newValue.text && digits.length <= 10) return newValue;
    // Typing past the end is ignored; pasting a number with its country code drops the code.
    if (digits.length > 10 && newValue.text.length - oldValue.text.length == 1) return oldValue;
    final kept = digits.length > 10 ? digits.substring(digits.length - 10) : digits;
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }
}
