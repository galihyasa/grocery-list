import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'main_navigation_screen.dart';
import 'register_screen.dart';
import 'splash_screen.dart';

class LoginScreen extends StatelessWidget {
  final AuthService auth;
  const LoginScreen({required this.auth, super.key});
  @override
  Widget build(BuildContext context) => AccountForm(auth: auth);
}

// Login dan registrasi berbagi kolom serta aturan yang sama.
class AccountForm extends StatefulWidget {
  final AuthService auth;
  final bool register;
  const AccountForm({required this.auth, this.register = false, super.key});
  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      repeat = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    for (final c in [name, email, password, repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    try {
      if (widget.register) {
        await widget.auth.register(name.text, email.text, password.text);
        if (mounted) Navigator.pop(context, email.text.trim());
      } else {
        final user = await widget.auth.login(email.text, password.text);
        if (!mounted) return;
        replaceAll(
          context,
          MainNavigationScreen(auth: widget.auth, user: user),
        );
        message(context, 'Login berhasil');
      }
    } catch (e) {
      if (mounted) message(context, errorText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> switchMode() async {
    if (widget.register) {
      Navigator.pop(context);
      return;
    }
    final address = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => RegisterScreen(auth: widget.auth)),
    );
    if (mounted && address != null) {
      email.text = address;
      password.clear();
      message(context, 'Akun berhasil dibuat');
    }
  }

  @override
  Widget build(BuildContext context) {
    final register = widget.register;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/icons/logo.png', height: 32),
                          const SizedBox(width: 9),
                          const Text('Grocery List', style: subtitle),
                        ],
                      ),
                      Image.asset(
                        'assets/images/${register ? 'register' : 'login'}.jpg',
                        height: register ? 125 : 190,
                      ),
                      Text(
                        register ? 'Buat Akun Baru' : 'Selamat Datang Kembali',
                        style: heading,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        register
                            ? 'Daftar untuk mulai merencanakan belanja'
                            : 'Masuk untuk mengatur daftar belanjamu',
                        style: secondary,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      if (register)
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
                      AccountInput(
                        password,
                        'Kata sandi',
                        register ? 'Minimal 8 karakter' : 'Masukkan kata sandi',
                        Icons.lock_outline_rounded,
                        Validators.password,
                        secret: true,
                      ),
                      if (register)
                        AccountInput(
                          repeat,
                          'Konfirmasi kata sandi',
                          'Ulangi kata sandi',
                          Icons.lock_outline_rounded,
                          (s) => s == null || s.isEmpty
                              ? 'Konfirmasi wajib diisi'
                              : s != password.text
                              ? 'Kata sandi tidak sama'
                              : null,
                          secret: true,
                        ),
                      const SizedBox(height: 6),
                      ActionButton(
                        register ? 'Daftar' : 'Masuk',
                        submit,
                        busy: busy,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            register
                                ? 'Sudah punya akun?'
                                : 'Belum punya akun?',
                            style: secondary,
                          ),
                          TextButton(
                            onPressed: busy ? null : switchMode,
                            child: Text(
                              register ? 'Masuk' : 'Daftar Sekarang',
                              style: strong,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
