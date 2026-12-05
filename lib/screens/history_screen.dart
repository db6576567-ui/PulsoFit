import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/workout.dart';
import '../services/storage_service.dart';
import '../widgets/common.dart';
import 'detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final StorageService _storage = StorageService();
  List<Workout>? _items;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _storage.loadWorkouts();
    if (mounted) setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Aún no hay entrenamientos.\nInicia uno desde la pestaña Inicio.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final steps = items.fold<int>(0, (a, w) => a + w.steps);
    final meters = items.fold<double>(0, (a, w) => a + w.meters);
    final seconds = items.fold<int>(0, (a, w) => a + w.seconds);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        MetricGrid(children: [
          MetricCard(
              icon: Icons.flag, label: 'Sesiones', value: '${items.length}'),
          MetricCard(
              icon: Icons.directions_walk,
              label: 'Pasos totales',
              value: '$steps'),
          MetricCard(
              icon: Icons.route,
              label: 'Distancia total',
              value: formatDistance(meters)),
          MetricCard(
              icon: Icons.timer,
              label: 'Tiempo total',
              value: formatDuration(seconds)),
        ]),
        const SizedBox(height: 16),
        for (final w in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.directions_run),
                title: Text(formatDate(w.date)),
                subtitle: Text('${formatDuration(w.seconds)} · '
                    '${w.steps} pasos · ${formatDistance(w.meters)}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DetailScreen(workout: w)));
                  await _load();
                },
              ),
            ),
          ),
      ],
    );
  }
}
