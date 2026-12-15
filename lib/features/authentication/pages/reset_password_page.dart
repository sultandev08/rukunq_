import 'package:flutter/material.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../widgets/auth_layout.dart';

class ResetPasswordPage extends StatefulWidget {
  final String targetContact;

  const ResetPasswordPage({super.key, required this.targetContact});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _savePassword() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pushReplacementNamed(context, AppRoutes.passwordSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: AppCard(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Buat Kata Sandi Baru',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'Kata Sandi Baru',
                hintText: 'Minimal 8 karakter',
                controller: _newPasswordController,
                obscureText: _obscureNew,
                validator: AppValidators.password,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  icon: Icon(
                    _obscureNew
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Konfirmasi Kata Sandi',
                hintText: 'Ulangi kata sandi baru',
                controller: _confirmPasswordController,
                obscureText: _obscureConfirm,
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Konfirmasi kata sandi wajib diisi.';
                  }
                  if (val != _newPasswordController.text) {
                    return 'Kedua kata sandi harus sama.';
                  }
                  return null;
                },
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                  icon: Icon(
                    _obscureConfirm
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Gunakan kombinasi huruf dan angka. Kedua kata sandi harus sama.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Simpan Kata Sandi',
                expand: true,
                onPressed: _savePassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}