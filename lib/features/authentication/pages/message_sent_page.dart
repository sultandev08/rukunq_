import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/app_store.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_card.dart';
import '../widgets/auth_layout.dart';

class MessageSentPage extends StatelessWidget {
  const MessageSentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AppStore>().currentUser != null;

    return AuthLayout(
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.tealPrimary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.textPrimary,
                size: 32,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pesan Terkirim',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pengurus RT akan membalas melalui WhatsApp dalam 1×24 jam.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: isLoggedIn ? 'Kembali ke Beranda' : 'Kembali ke Login',
              expand: true,
              onPressed: () {
                if (isLoggedIn) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.residentShell,
                    (_) => false,
                  );
                } else {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (_) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}