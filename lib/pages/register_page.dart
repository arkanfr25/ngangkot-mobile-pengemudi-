import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final city = TextEditingController(text: 'Bandung');
  final password = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    name.dispose(); email.dispose(); phone.dispose(); city.dispose(); password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if ([name, email, phone, city, password].any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data terlebih dahulu.')));
      return;
    }
    setState(() => loading = true);
    try {
      await AuthService().register(
        name: name.text.trim(),
        email: email.text.trim(),
        phone: phone.text.trim(),
        city: city.text.trim(),
        password: password.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registrasi berhasil. Silakan login.')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pengemudi')),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        const Icon(Icons.person_add_alt_1, size: 58, color: Color(0xFF2867A5)),
        const SizedBox(height: 22),
        AppTextField(label: 'Nama lengkap', hint: 'Nama sesuai identitas', controller: name),
        const SizedBox(height: 16),
        AppTextField(label: 'Email', hint: 'contoh@email.com', controller: email,
          keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 16),
        AppTextField(label: 'Nomor telepon', hint: '08xxxxxxxxxx', controller: phone,
          keyboardType: TextInputType.phone),
        const SizedBox(height: 16),
        AppTextField(label: 'Kota operasional', hint: 'Bandung', controller: city),
        const SizedBox(height: 16),
        AppTextField(label: 'Kata sandi', hint: 'Buat kata sandi', controller: password,
          obscureText: true),
        const SizedBox(height: 25),
        PrimaryButton(title: 'Daftar', onPressed: _register, loading: loading),
      ]),
    );
  }
}
