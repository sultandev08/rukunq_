import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../models/user_model.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController =
      TextEditingController(text: 'admin@rukunq.id');
  final _passwordController = TextEditingController(text: 'rukunq2026');

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final store = context.read<AppStore>();

    final errorMessage = await store.loginWithCredentials(
      identifier: _identifierController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    Navigator.pushReplacementNamed(
      context,
      store.currentUser?.role == UserRole.admin
          ? AppRoutes.adminShell
          : AppRoutes.residentShell,
    );
  }

  Future<void> _handleDemoResidentLogin() async {
    setState(() => _isLoading = true);
    final store = context.read<AppStore>();

    final errorMessage = await store.loginAsDemoResident();

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    Navigator.pushReplacementNamed(context, AppRoutes.residentShell);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Masuk ke RukunQ',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Gunakan akun warga atau pengurus RT yang terdaftar',
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 22),
          AppTextField(
            label: 'Email atau Nomor HP',
            hintText: 'admin@rukunq.id atau 0812-3456-7890',
            controller: _identifierController,
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                AppValidators.requiredField(v, 'Email atau nomor HP'),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Kata Sandi',
            hintText: 'Masukkan kata sandi',
            controller: _passwordController,
            obscureText: _obscurePassword,
            validator: (v) => AppValidators.requiredField(v, 'Kata sandi'),
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _isLoading
                  ? null
                  : () => Navigator.pushNamed(
                        context,
                        AppRoutes.forgotPassword,
                      ),
              child: const Text('Lupa kata sandi?'),
            ),
          ),
          const SizedBox(height: 10),
          AppButton(
            label: 'Masuk',
            expand: true,
            isLoading: _isLoading,
            onPressed: _handleLogin,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Masuk sebagai Warga (demo)',
            isOutlined: true,
            expand: true,
            onPressed: _isLoading ? null : _handleDemoResidentLogin,
          ),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Belum punya akun?',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () => Navigator.pushNamed(
                          context,
                          AppRoutes.contactAdmin,
                        ),
                child: const Text('Hubungi pengurus RT'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}