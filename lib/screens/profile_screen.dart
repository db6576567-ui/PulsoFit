import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/theme.dart';
import '../core/validators.dart';
import '../models/profile.dart';
import '../services/storage_service.dart';
import 'register_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with WidgetsBindingObserver {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _goal = TextEditingController();
  Profile _profile = const Profile();
  bool _location = false;
  bool _activity = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    _checkPermissions();
  }

  Future<void> _load() async {
    final p = await StorageService().loadProfile();
    if (!mounted) return;
    _name.text = p.name;
    _height.text = '${p.heightCm}';
    _weight.text = '${p.weightKg}';
    _goal.text = '${p.goalSteps}';
    setState(() => _profile = p);
  }

  Future<void> _checkPermissions() async {
    try {
      final l = await Geolocator.checkPermission();
      final a = await Permission.activityRecognition.isGranted;
      if (!mounted) return;
      setState(() {
        _location = l == LocationPermission.always ||
            l == LocationPermission.whileInUse;
        _activity = a;
      });
    } catch (e) {
      debugPrint('Permisos: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final p = Profile(
      name: _name.text.trim(),
      email: _profile.email,
      heightCm: int.parse(_height.text),
      weightKg: int.parse(_weight.text),
      goalSteps: int.parse(_goal.text),
    );
    await StorageService().saveProfile(p);
    if (!mounted) return;
    setState(() => _profile = p);
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Perfil guardado')));
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar tu cuenta?'),
        content: const Text('Se borran tus datos y todo el historial.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService().clearAll();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
  }

  Widget _field(TextEditingController c, String label,
          String? Function(String?) validator,
          {bool number = true}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: c,
          keyboardType: number ? TextInputType.number : TextInputType.name,
          decoration: InputDecoration(labelText: label),
          validator: validator,
        ),
      );

  Widget _permission(String title, bool granted) => ListTile(
        leading: Icon(granted ? Icons.check_circle : Icons.error,
            color: granted ? Colors.green : AppColors.orange),
        title: Text(title),
        subtitle: Text(granted ? 'Concedido' : 'Pendiente'),
        trailing: const Icon(Icons.settings),
        onTap: openAppSettings,
      );

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.violet,
              child: Text(_profile.initial,
                  style: const TextStyle(fontSize: 36, color: Colors.white)),
            ),
            const SizedBox(height: 8),
            Text(_profile.email),
            const SizedBox(height: 18),
            _field(
                _name,
                'Nombre',
                (v) =>
                    v == null || v.trim().length < 2 ? 'Escribe tu nombre' : null,
                number: false),
            _field(_height, 'Estatura (cm)', numberInRange(100, 230)),
            _field(_weight, 'Peso (kg)', numberInRange(30, 250)),
            _field(_goal, 'Meta diaria de pasos', numberInRange(500, 50000)),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: _save, child: const Text('Guardar cambios')),
            ),
            const SizedBox(height: 18),
            Card(
              child: Column(children: [
                _permission('Ubicación', _location),
                _permission('Actividad física', _activity),
              ]),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Eliminar cuenta'),
            ),
          ],
        ),
      ),
    );
  }
}
