
import 'package:flutter/material.dart';

import '../models/driver_model.dart';
import '../services/auth_service.dart';
import '../constants/app_colors.dart';

import 'dashboard_page.dart';
import 'login_page.dart';
import 'verification_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<DriverModel?> driverFuture;

  @override
  void initState() {
    super.initState();
    driverFuture = AuthService().currentDriver();
  }

  void retry() {
    setState(() {
      driverFuture = AuthService().currentDriver();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DriverModel?>(
      future: driverFuture,
      builder: (context, snapshot) {

        // PROSES LOADING
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryBlue,
              ),
            ),
          );
        }

        // JIKA TERJADI ERROR
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 55,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Gagal memuat aplikasi',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: retry,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // JIKA PENGEMUDI SUDAH LOGIN
        if (snapshot.data != null) {
          if (snapshot.data!.status != 'verified') {
            return VerificationPage(driver: snapshot.data!);
          }
          return DashboardPage(
            driver: snapshot.data!,
          );
        }

        // JIKA BELUM LOGIN
        return const LoginPage();
      },
    );
  }
}