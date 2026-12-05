import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../controllers/motion_controller.dart';
import '../core/permissions.dart';
import '../widgets/charts.dart';

/// Monitor en vivo: útil para demostrar cada sensor.
class SensorsScreen extends StatefulWidget {
  const SensorsScreen({super.key});

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen>
    with WidgetsBindingObserver {
  final MotionController _motion = MotionController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _motion.start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _motion.stop();
    } else if (state == AppLifecycleState.resumed) {
      _motion.start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _motion.dispose();
    super.dispose();
  }

  Future<void> _allowSteps() async {
    final ok = await ensureActivityPermission(context);
    if (ok && mounted) {
      _motion.stop();
      await _motion.start();
    }
  }

  String _status(SensorStatus s) => switch (s) {
        SensorStatus.waiting => 'Esperando datos…',
        SensorStatus.active => 'Activo',
        SensorStatus.unavailable => 'No disponible en este equipo',
        SensorStatus.denied => 'Permiso pendiente',
      };

  Widget _card(IconData icon, String title, SensorStatus status,
      List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(icon, size: 32),
                title: Text(title),
                subtitle: Text(_status(status)),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _axes(double x, double y, double z, String unit) => Row(
        children: [
          for (final (name, v) in [('X', x), ('Y', y), ('Z', z)])
            Expanded(
              child: Column(children: [
                Text(name),
                Text(v.toStringAsFixed(2),
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        fontFeatures: [FontFeature.tabularFigures()])),
                Text(unit, style: const TextStyle(fontSize: 12)),
              ]),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _motion,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(Icons.speed, 'Acelerómetro', _motion.accStatus, [
            _axes(_motion.ax, _motion.ay, _motion.az, 'm/s²'),
            const SizedBox(height: 12),
            Text('Estado: ${_motion.analyzer.intensity.label}  ·  '
                'Intensidad ${_motion.analyzer.level.toStringAsFixed(2)} m/s²  ·  '
                '${_motion.analyzer.cadence} zancadas/min'),
            LiveChart(values: _motion.history),
          ]),
          _card(Icons.threed_rotation, 'Giroscopio', _motion.gyroStatus, [
            _axes(_motion.gx, _motion.gy, _motion.gz, 'rad/s'),
            const SizedBox(height: 12),
            Text('Inclinación: ${_motion.tiltFront.round()}° adelante/atrás, '
                '${_motion.tiltSide.round()}° lateral'),
            Text('Orientación relativa: ${_motion.heading.round()}°  ·  '
                'Giros: ${_motion.turns}'),
            const SizedBox(height: 8),
            Center(
              child: Transform.rotate(
                angle: -_motion.heading * 3.14159265 / 180,
                child: const Icon(Icons.navigation, size: 56),
              ),
            ),
          ]),
          _card(Icons.directions_walk, 'Podómetro', _motion.stepStatus, [
            Text('${_motion.steps} pasos en esta vista',
                style: Theme.of(context).textTheme.headlineSmall),
            if (_motion.stepStatus == SensorStatus.denied)
              FilledButton(
                  onPressed: _allowSteps,
                  child: const Text('Permitir actividad física')),
          ]),
        ],
      ),
    );
  }
}
