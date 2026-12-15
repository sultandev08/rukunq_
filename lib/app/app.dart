import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../features/authentication/pages/contact_admin_page.dart';
import '../features/authentication/pages/forgot_password_page.dart';
import '../features/authentication/pages/login_page.dart';
import '../features/authentication/pages/message_sent_page.dart';
import '../features/authentication/pages/otp_verification_page.dart';
import '../features/authentication/pages/password_success_page.dart';
import '../features/authentication/pages/reset_password_page.dart';
import '../features/payment/pages/payment_page.dart';
import '../features/payment/pages/payment_success_page.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../navigation/admin_shell.dart';
import '../navigation/resident_shell.dart';
import '../services/app_store.dart';
import 'app_theme.dart';
import 'router.dart';

class RukunQApp extends StatelessWidget {
  const RukunQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RukunQ - Sistem Informasi & Keuangan Warga RT 05/RW 03',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer<AppStore>(
        builder: (context, store, _) {
          final user = store.currentUser;
          if (user == null) {
            return const LoginPage();
          }
          if (user.role == UserRole.admin) {
            return const AdminShell();
          }
          return const ResidentShell();
        },
      ),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.login:
            return MaterialPageRoute(builder: (_) => const LoginPage());
          case AppRoutes.forgotPassword:
            return MaterialPageRoute(
                builder: (_) => const ForgotPasswordPage());
          case AppRoutes.otpVerification:
            final contact = settings.arguments as String? ?? '0812-3456-7890';
            return MaterialPageRoute(
              builder: (_) => OtpVerificationPage(targetContact: contact),
            );
          case AppRoutes.resetPassword:
            final contact = settings.arguments as String? ?? '0812-3456-7890';
            return MaterialPageRoute(
              builder: (_) => ResetPasswordPage(targetContact: contact),
            );
          case AppRoutes.passwordSuccess:
            return MaterialPageRoute(
                builder: (_) => const PasswordSuccessPage());
          case AppRoutes.contactAdmin:
            return MaterialPageRoute(builder: (_) => const ContactAdminPage());
          case AppRoutes.messageSent:
            return MaterialPageRoute(builder: (_) => const MessageSentPage());
          case AppRoutes.adminShell:
            return MaterialPageRoute(builder: (_) => const AdminShell());
          case AppRoutes.residentShell:
            final initialTab = settings.arguments as int? ?? 0;
            return MaterialPageRoute(
              builder: (_) => ResidentShell(initialTabIndex: initialTab),
            );
          case AppRoutes.residentPayDues:
            return MaterialPageRoute(builder: (_) => const PaymentPage());
          case AppRoutes.residentPaymentSuccess:
            final tx = settings.arguments as CashTransaction;
            return MaterialPageRoute(
              builder: (_) => PaymentSuccessPage(transaction: tx),
            );
          default:
            return MaterialPageRoute(builder: (_) => const LoginPage());
        }
      },
    );
  }
}