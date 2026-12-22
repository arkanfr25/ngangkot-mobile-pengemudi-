import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/auth_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'dashboard_page.dart';
import 'register_page.dart';
import 'verification_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;
  bool loading = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      _message('Email dan kata sandi wajib diisi.');
      return;
    }
    setState(() => loading = true);
    try {
      final driver = await AuthService().login(email.text.trim(), password.text);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => driver.status == 'verified'
            ? DashboardPage(driver: driver)
            : VerificationPage(driver: driver),
      ));
    } catch (e) {
      _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 35, 22, 24),
          children: [
            const SizedBox(height: 15),
            const Text('Ngangkot', style: TextStyle(
              color: AppColors.navy, fontSize: 34, fontWeight: FontWeight.w800,
            )),
            const Text('PENGEMUDI', style: TextStyle(
              color: AppColors.primaryBlue, fontSize: 12, fontWeight: FontWeight.bold,
              letterSpacing: 1,
            )),
            const SizedBox(height: 48),
            const Text('Selamat datang!', style: TextStyle(
              fontSize: 27, fontWeight: FontWeight.bold, color: AppColors.textDark,
            )),
            const SizedBox(height: 7),
            const Text('Masuk untuk mulai operasional hari ini.',
                style: TextStyle(color: AppColors.greyText)),
            const SizedBox(height: 38),
            AppTextField(
              label: 'Email',
              hint: 'contoh@email.com',
              controller: email,
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Kata sandi',
              hint: 'Masukkan kata sandi',
              controller: password,
              icon: Icons.lock_outline,
              obscureText: obscure,
              suffixIcon: IconButton(
                onPressed: () => setState(() => obscure = !obscure),
                icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _message('Silakan hubungi pengelola untuk reset kata sandi.'),
                child: const Text('Lupa kata sandi?'),
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(title: 'Masuk', onPressed: _login, loading: loading),
            const SizedBox(height: 16),
            Center(child: Column(children: [
              const Text('Belum memiliki akun?', style: TextStyle(color: AppColors.greyText)),
              TextButton(
                onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const RegisterPage())),
                child: const Text('Daftar sebagai pengemudi',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ])),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(15)),
              child: const Row(children: [
                Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 28),
                SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Butuh bantuan?', style: TextStyle(
                    color: AppColors.navy, fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Text('Hubungi pengelola Ngangkot',
                    style: TextStyle(color: AppColors.greyText, fontSize: 12)),
                ])),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}