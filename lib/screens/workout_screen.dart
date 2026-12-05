import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../controllers/motion_controller.dart';
import '../controllers/workout_controller.dart';
import '../core/format.dart';
import '../core/permissions.dart';
import '../models/profile.dart';
import '../services/storage_service.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/route_map.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, required this.profile});

  final Profile profile;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen>
    with WidgetsBindingObserver {
  late final WorkoutController _c = WorkoutController(widget.profile);
  bool _preparing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Muestra la ubicación real antes de iniciar.
    WidgetsBinding.instance.addPostFrameCallback((_) => _preview());
  }

  Future<void> _preview() async {
    if (!mounted) return;
    setState(() => _preparing = true);
    try {
      await ensureLocationPermission(context);
      if (mounted) await _c.gps.start();
    } catch (e) {
      debugPrint('Vista previa GPS: $e');
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Equivalente a onPause/onResume de Android.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _c.pause(byBackground: true);
      _c.gps.stop();
    } else if (state == AppLifecycleState.resumed) {
      if (_c.pausedByBackground) {
        _c.start();
      } else if (_c.state == WorkoutState.ready) {
        _c.gps.start();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_preparing) return;
    setState(() => _preparing = true);
    try {
      await ensureActivityPermission(context);
      if (!mounted) return;
      await ensureLocationPermission(context);
      if (!mounted) return;
      _c.start();
    } catch (e) {
      debugPrint('Error al preparar: $e');
      if (mounted) _c.start();
    } finally {
      if (mounted) setState(() => _preparing = false);
    }
  }

  Future<void> _finish() async {
    if (_saving) return;
    _c.pause();
    if (!_c.hasData) {
      Navigator.pop(context);
      return;
    }
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Terminar entrenamiento?'),
        content: Text('${formatDuration(_c.seconds)} · ${_c.steps} pasos · '
            '${formatDistance(_c.gpsMeters)}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, 'discard'),
              child: const Text('Descartar')),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Volver')),
          FilledButton(
              onPressed: () => Navigator.pop(context, 'save'),
              child: const Text('Guardar')),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'save') {
      _saving = true;
      try {
        await StorageService().saveWorkout(_c.buildWorkout());
      } catch (e) {
        _saving = false;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No se pudo guardar.')));
        }
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entrenamiento guardado')));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Entrenamiento'),
          leading: BackButton(onPressed: _finish),
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _c,
            builder: (context, _) => OrientationBuilder(
              builder: (context, orientation) {
                final map = RouteMap(
                    route: _c.route,
                    current: _c.current,
                    accuracy: _c.accuracy,
                    follow: true);
                final panel = _panel(context);
                return orientation == Orientation.portrait
                    ? Column(children: [
                        Expanded(flex: 4, child: map),
                        Expanded(flex: 6, child: panel),
                      ])
                    : Row(children: [
                        Expanded(child: map),
                        Expanded(child: panel),
                      ]);
              },
            ),
          ),
        ),
        bottomNavigationBar: ListenableBuilder(
          listenable: _c,
          builder: (context, _) => _controls(),
        ),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final theme = Theme.of(context);
    final m = _c.motion;
    final warnings = <String>[
      if (_c.gps.message != null) _c.gps.message!,
      if ((_c.accuracy ?? 0) > 30)
        'Señal débil: la ruta se registra con error de 30 m o menos.',
      if (m.stepStatus == SensorStatus.denied)
        'Sin permiso de actividad física: no se cuentan pasos.',
      if (m.stepStatus == SensorStatus.unavailable)
        'Este equipo no tiene podómetro.',
      if (m.accStatus == SensorStatus.unavailable)
        'Este equipo no tiene acelerómetro.',
      if (m.gyroStatus == SensorStatus.unavailable)
        'Este equipo no tiene giroscopio.',
    ];
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Center(
          child: Text(formatDuration(_c.seconds),
              style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()])),
        ),
        Center(
          child: Chip(
            avatar: Icon(m.running ? Icons.sensors : Icons.sensors_off),
            label: Text(m.running
                ? '${m.analyzer.intensity.label} · sensores activos'
                : 'Sensores en pausa'),
          ),
        ),
        for (final w in warnings)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('⚠ $w',
                style: TextStyle(color: theme.colorScheme.error)),
          ),
        const SizedBox(height: 10),
        MetricGrid(children: [
          MetricCard(
              icon: Icons.directions_walk,
              label: 'Pasos',
              value: '${_c.steps}'),
          MetricCard(
              icon: Icons.route,
              label: 'Distancia GPS',
              value: formatDistance(_c.gpsMeters)),
          MetricCard(
              icon: Icons.straighten,
              label: 'Distancia por pasos',
              value: formatDistance(_c.stepMeters)),
          MetricCard(
              icon: Icons.speed,
              label: 'Velocidad',
              value: '${_c.speedKmh.toStringAsFixed(1)} km/h'),
          MetricCard(
              icon: Icons.graphic_eq,
              label: 'Zancadas por min',
              value: '${m.analyzer.cadence}'),
          MetricCard(
              icon: Icons.rotate_right,
              label: 'Giros',
              value: '${m.turns}'),
          MetricCard(
              icon: Icons.screen_rotation,
              label: 'Inclinación',
              value: '${m.tiltFront.round()}° / ${m.tiltSide.round()}°'),
          MetricCard(
              icon: Icons.local_fire_department,
              label: 'Calorías (aprox.)',
              value: '${_c.calories.round()}'),
        ]),
        const SizedBox(height: 10),
        LiveChart(values: m.history),
        if (_c.current != null)
          Text(
            'Lat ${_c.current!.latitude.toStringAsFixed(5)}, '
            'Lon ${_c.current!.longitude.toStringAsFixed(5)} '
            '(±${_c.accuracy?.round()} m)',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }

  Widget _controls() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: switch (_c.state) {
          WorkoutState.ready => FilledButton.icon(
              onPressed: _preparing ? null : _start,
              icon: const Icon(Icons.play_arrow),
              label: Text(_preparing ? 'Preparando…' : 'Iniciar'),
            ),
          _ => Row(children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _c.state == WorkoutState.running
                      ? () => _c.pause()
                      : _c.start,
                  icon: Icon(_c.state == WorkoutState.running
                      ? Icons.pause
                      : Icons.play_arrow),
                  label: Text(_c.state == WorkoutState.running
                      ? 'Pausar'
                      : 'Reanudar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _finish,
                  icon: const Icon(Icons.stop),
                  label: const Text('Terminar'),
                ),
              ),
            ]),
        },
      ),
    );
  }
}
