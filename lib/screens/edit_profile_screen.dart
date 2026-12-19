import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel user;
  final AuthService auth;
  const EditProfileScreen({required this.user, required this.auth, super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.user.fullName),
      email = TextEditingController(text: widget.user.email);
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate() || busy) return;
    setState(() => busy = true);
    try {
      final user = await widget.auth.update(name.text, email.text);
      if (mounted) Navigator.pop(context, user);
    } catch (e) {
      if (mounted) {
        setState(() => busy = false);
        message(context, errorText(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: SafeArea(
        child: Form(
          key: form,
          child: ListView(
            padding: pad,
            children: [
              const SizedBox(height: 24),
              AccountInput(
                name,
                'Nama lengkap',
                'Masukkan nama lengkap',
                Icons.person_outline,
                Validators.name,
              ),
              AccountInput(
                email,
                'Email',
                'nama@email.com',
                Icons.mail_outline_rounded,
                Validators.email,
                email: true,
              ),
              const SizedBox(height: 10),
              ActionButton('Simpan Perubahan', submit, busy: busy),
            ],
          ),
        ),
      ),
    ),
  );
}
