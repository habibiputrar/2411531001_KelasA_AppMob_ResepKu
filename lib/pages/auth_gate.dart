import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/pages/home_page.dart';
import 'package:resepku/pages/login_page.dart';
import 'package:resepku/services/auth_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<String?> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = context.read<AuthService>().authStateChanges();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<String?>(
    stream: _authStream,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Scaffold(
          body: Center(
            child: Text('Gagal membaca sesi. Buka kembali aplikasi.'),
          ),
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return snapshot.data == null ? const LoginPage() : const HomePage();
    },
  );
}
