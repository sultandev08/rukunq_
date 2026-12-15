import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../widgets/auth_layout.dart';

class OtpVerificationPage extends StatefulWidget {
  final String targetContact;

  const OtpVerificationPage({
    super.key,
    required this.targetContact,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _secondsRemaining = 45;
  Timer? _timer;
  bool _isVerifying = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    // Pre-fill 3 digit awal sesuai ilustrasi mockup agar memudahkan pengujian
    _controllers[0].text = '4';
    _controllers[1].text = '8';
    _controllers[2].text = '2';
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        if (mounted) setState(() => _secondsRemaining = 0);
      } else {
        if (mounted) setState(() => _secondsRemaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _maskedContact {
    final c = widget.targetContact.trim();
    if (c.contains('@')) return c;
    if (c.length >= 8) {
      return '${c.substring(0, 4)}-****-${c.substring(c.length - 4)}';
    }
    return '0812-****-7890';
  }

  String get _otpCode => _controllers.map((e) => e.text).join();

  Future<void> _verifyCode() async {
    setState(() => _errorText = null);
    final code = _otpCode;
    if (code.length < 6) {
      setState(() => _errorText = 'Masukkan lengkap 6 digit kode verifikasi.');
      return;
    }

    setState(() => _isVerifying = true);
    final ok = await context
        .read<AppStore>()
        .otpService
        .verifyOtp(widget.targetContact, code);
    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (!ok) {
      setState(() => _errorText = 'Kode OTP tidak valid.');
      return;
    }

    Navigator.pushReplacementNamed(
      context,
      AppRoutes.resetPassword,
      arguments: widget.targetContact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime =
        '00:${_secondsRemaining.toString().padLeft(2, '0')}';

    return AuthLayout(
      child: AppCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Verifikasi Kode',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Masukkan kode 6 digit yang dikirim ke $_maskedContact.',
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                return SizedBox(
                  width: 46,
                  height: 54,
                  child: TextField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                          color: AppColors.tealPrimary,
                          width: 2,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 5) {
                        _focusNodes[index + 1].requestFocus();
                      } else if (value.isEmpty && index > 0) {
                        _focusNodes[index - 1].requestFocus();
                      }
                    },
                  ),
                );
              }),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                if (_secondsRemaining > 0)
                  Text(
                    'Kirim ulang kode dalam $formattedTime',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  TextButton(
                    onPressed: () {
                      context
                          .read<AppStore>()
                          .otpService
                          .sendOtp(widget.targetContact);
                      _startTimer();
                    },
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Text(
                      'Kirim Ulang Kode Verifikasi',
                      style: TextStyle(
                        color: AppColors.tealDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'Verifikasi',
              expand: true,
              isLoading: _isVerifying,
              onPressed: _verifyCode,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (_) => false,
                ),
                child: const Text(
                  'Kembali ke Login',
                  style: TextStyle(
                    color: AppColors.navyDark,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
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