import 'package:flutter/material.dart';

import '../core/validators.dart';
import '../models/profile.dart';
import '../services/account_service.dart';
import '../widgets/brand.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidden = true;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _height, _weight, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await AccountService().register(
        Profile(
          name: _name.text.trim(),
          email: _email.text.trim(),
          heightCm: int.parse(_height.text),
          weightKg: int.parse(_weight.text),
        ),
        _password.text,
      );
    } catch (e) {
      debugPrint('Registro: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo crear la cuenta.')));
      return;
    }
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    required String? Function(String?) validator,
    TextInputType? keyboard,
    bool secret = false,
    Widget? suffix,
    ValueChanged<String>? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        obscureText: secret && _hidden,
        textInputAction: TextInputAction.next,
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
            labelText: label, prefixIcon: Icon(icon), suffixIcon: suffix),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          // Column (no ListView) para que se validen todos los campos.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const BrandLogo(size: 84),
                const SizedBox(height: 16),
                Text('Crea tu perfil',
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                const Text('Tus datos se quedan en este teléfono.'),
                const SizedBox(height: 24),
                _field(_name, 'Nombre', Icons.person,
                    validator: (v) => v == null || v.trim().length < 2
                        ? 'Escribe tu nombre'
                        : null),
                _field(_email, 'Correo electrónico', Icons.mail,
                    keyboard: TextInputType.emailAddress,
                    validator: (v) =>
                        isValidEmail(v ?? '') ? null : 'Correo no válido'),
                _field(_height, 'Estatura en cm', Icons.height,
                    keyboard: TextInputType.number,
                    validator: numberInRange(100, 230)),
                _field(_weight, 'Peso en kg', Icons.monitor_weight,
                    keyboard: TextInputType.number,
                    validator: numberInRange(30, 250)),
                _field(
                  _password,
                  'Contraseña',
                  Icons.lock,
                  secret: true,
                  onChanged: (_) => setState(() {}),
                  suffix: IconButton(
                    tooltip: _hidden ? 'Mostrar' : 'Ocultar',
                    icon: Icon(
                        _hidden ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                  validator: (v) => isStrongPassword(v ?? '')
                      ? null
                      : 'Cumple los requisitos de abajo',
                ),
                for (final rule in passwordRules.entries)
                  Row(children: [
                    Icon(
                        rule.value(_password.text)
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        size: 18,
                        color: rule.value(_password.text)
                            ? Colors.green
                            : theme.colorScheme.outline),
                    const SizedBox(width: 8),
                    Text(rule.key),
                  ]),
                const SizedBox(height: 14),
                _field(_confirm, 'Confirmar contraseña', Icons.lock_outline,
                    secret: true,
                    validator: (v) => v != _password.text
                        ? 'Las contraseñas no coinciden'
                        : null),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: Text(_saving ? 'Guardando…' : 'Continuar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
