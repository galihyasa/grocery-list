import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatelessWidget {
  final AuthService auth;
  const RegisterScreen({required this.auth, super.key});
  @override
  Widget build(BuildContext context) => AccountForm(auth: auth, register: true);
}
