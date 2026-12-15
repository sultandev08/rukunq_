import 'package:flutter/material.dart';

import '../widgets/auth_layout.dart';
import '../widgets/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthLayout(
      child: LoginForm(),
    );
  }
}