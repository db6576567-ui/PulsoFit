import 'package:flutter/material.dart';

import '../core/permissions.dart';
import '../services/account_service.dart';
import '../services/auth_service.dart';
import '../widgets/brand.dart';
import 'home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _password = TextEditingController();
  bool _busy = false;
  bool _hasReader = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _auth.hasBiometricHardware().then((value) {
      if (mounted) setState(() => _hasReader = value);
    });
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _enter() => Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => const HomeShell()));

  /// Solo para teléfonos sin lector de huella.
  Future<void> _loginWithPassword() async {
    setState(() => _busy = true);
    final ok = await AccountService().verifyPassword(_password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = ok ? null : 'Contraseña incorrecta.';
    });
    if (ok) _enter();
  }

  Future<void> _login() async {
    final accepted = await showRationale(
      context,
      icon: Icons.fingerprint,
      title: 'Acceso con huella',
      message: 'PulsoFit usará el lector de tu teléfono para proteger tu '
          'perfil. La huella nunca sale del dispositivo.',
    );
    if (!accepted || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await _auth.authenticate(biometricOnly: true);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = result.success ? null : result.message;
    });
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(result.message),
      backgroundColor:
          result.success ? Colors.green.shade700 : Colors.red.shade700,
    ));
    if (result.success) _enter();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const BrandLogo(size: 112),
                  const SizedBox(height: 24),
                  Text('PulsoFit',
                      style: theme.textTheme.displaySmall
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Text('Tu entrenamiento, medido en tiempo real',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 40),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(_error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: theme.colorScheme.error)),
                    ),
                  if (!_hasReader) ...[
                    const Text('Este teléfono no tiene lector de huella.'),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      onSubmitted: (_) => _loginWithPassword(),
                      decoration: const InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: Icon(Icons.lock)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _busy
                          ? null
                          : _hasReader
                              ? _login
                              : _loginWithPassword,
                      icon: Icon(_hasReader ? Icons.fingerprint : Icons.login),
                      label: Text(_busy
                          ? 'Verificando…'
                          : _hasReader
                              ? 'Entrar con huella'
                              : 'Entrar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
