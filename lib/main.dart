import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'services/account_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PulsoFitApp());
}

class PulsoFitApp extends StatelessWidget {
  const PulsoFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PulsoFit',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const StartGate(),
    );
  }
}

/// Sin cuenta se pide el registro; con cuenta, la verificación de identidad.
class StartGate extends StatefulWidget {
  const StartGate({super.key});

  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  late final Future<bool> _hasAccount = AccountService().hasAccount();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _hasAccount,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        return snapshot.data! ? const LoginScreen() : const RegisterScreen();
      },
    );
  }
}
