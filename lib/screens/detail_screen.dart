import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../core/format.dart';
import '../models/workout.dart';
import '../services/storage_service.dart';
import '../widgets/common.dart';
import '../widgets/route_map.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.workout});

  final Workout workout;

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar este entrenamiento?'),
        content: const Text('No se puede deshacer.'),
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
    await StorageService().deleteWorkout(workout);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final w = workout;
    final List<LatLng> points = [for (final s in w.route) ...s];
    return Scaffold(
      appBar: AppBar(
        title: Text(formatDate(w.date)),
        actions: [
          IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context)),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (points.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Esta sesión no tiene ruta GPS.'),
                ),
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(height: 320, child: RouteMap(route: w.route)),
              ),
            const SizedBox(height: 12),
            MetricGrid(children: [
              MetricCard(
                  icon: Icons.timer,
                  label: 'Duración',
                  value: formatDuration(w.seconds)),
              MetricCard(
                  icon: Icons.directions_walk,
                  label: 'Pasos',
                  value: '${w.steps}'),
              MetricCard(
                  icon: Icons.route,
                  label: 'Distancia GPS',
                  value: formatDistance(w.gpsMeters)),
              MetricCard(
                  icon: Icons.straighten,
                  label: 'Distancia por pasos',
                  value: formatDistance(w.stepMeters)),
              MetricCard(
                  icon: Icons.speed,
                  label: 'Velocidad media',
                  value: '${w.avgSpeedKmh.toStringAsFixed(1)} km/h'),
              MetricCard(
                  icon: Icons.bolt,
                  label: 'Velocidad máxima',
                  value: '${w.maxSpeedKmh.toStringAsFixed(1)} km/h'),
              MetricCard(
                  icon: Icons.local_fire_department,
                  label: 'Calorías (aprox.)',
                  value: '${w.calories.round()}'),
              MetricCard(
                  icon: Icons.rotate_right,
                  label: 'Giros',
                  value: '${w.turns}'),
            ]),
          ],
        ),
      ),
    );
  }
}
