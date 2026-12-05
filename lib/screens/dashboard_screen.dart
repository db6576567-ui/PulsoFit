import 'dart:math';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models/profile.dart';
import '../models/workout.dart';
import '../services/storage_service.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'detail_screen.dart';
import 'workout_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final StorageService _storage = StorageService();
  Profile _profile = const Profile();
  List<Workout> _workouts = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await _storage.loadProfile();
    final workouts = await _storage.loadWorkouts();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _workouts = workouts;
    });
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    await _load();
  }

  List<Workout> _onDay(DateTime day) => _workouts
      .where((w) =>
          w.date.year == day.year &&
          w.date.month == day.month &&
          w.date.day == day.day)
      .toList();

  Widget _hero(int steps) {
    final progress = min(1.0, steps / _profile.goalSteps);
    const white = TextStyle(color: Colors.white);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(children: [
        Row(children: [
          CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(_profile.initial,
                  style: const TextStyle(
                      color: AppColors.violet, fontWeight: FontWeight.w800))),
          const SizedBox(width: 12),
          Expanded(
            child: Text('¡Hola, ${_profile.firstName}!',
                style: white.copyWith(
                    fontSize: 22, fontWeight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 18),
        SizedBox(
          width: 170,
          height: 170,
          child: Stack(fit: StackFit.expand, children: [
            CircularProgressIndicator(
              value: progress,
              strokeWidth: 14,
              strokeCap: StrokeCap.round,
              color: Colors.white,
              backgroundColor: Colors.white24,
              semanticsLabel: 'Avance de la meta diaria',
            ),
            Padding(
              padding: const EdgeInsets.all(26),
              child: FittedBox(
                child: Column(children: [
                  Text('$steps',
                      style: white.copyWith(
                          fontSize: 36, fontWeight: FontWeight.w900)),
                  Text('de ${_profile.goalSteps} pasos', style: white),
                ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.violet),
          onPressed: () => _open(WorkoutScreen(profile: _profile)),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Nuevo entrenamiento'),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = _onDay(now);
    final steps = today.fold<int>(0, (a, w) => a + w.steps);
    final meters = today.fold<double>(0, (a, w) => a + w.meters);
    final seconds = today.fold<int>(0, (a, w) => a + w.seconds);
    final calories = today.fold<double>(0, (a, w) => a + w.calories);
    final week = [
      for (var i = 6; i >= 0; i--)
        _onDay(DateTime(now.year, now.month, now.day - i))
            .fold<int>(0, (a, w) => a + w.steps)
    ];
    final totalSteps = _workouts.fold<int>(0, (a, w) => a + w.steps);
    final totalMeters = _workouts.fold<double>(0, (a, w) => a + w.meters);
    final achievements = <(String, IconData, bool)>[
      ('Primer entreno', Icons.flag, _workouts.isNotEmpty),
      ('1,000 pasos', Icons.directions_walk, totalSteps >= 1000),
      ('Primer kilómetro', Icons.route, totalMeters >= 1000),
      ('5 sesiones', Icons.emoji_events, _workouts.length >= 5),
    ];
    Widget title(String text) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Text(text,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800)),
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _hero(steps),
        title('Hoy'),
        MetricGrid(children: [
          MetricCard(
              icon: Icons.directions_walk,
              label: 'Pasos acumulados',
              value: '$steps',
              color: AppColors.violet),
          MetricCard(
              icon: Icons.route,
              label: 'Distancia',
              value: formatDistance(meters),
              color: AppColors.cyan),
          MetricCard(
              icon: Icons.local_fire_department,
              label: 'Calorías (aprox.)',
              value: '${calories.round()} kcal',
              color: const Color(0xFFD6106A)),
          MetricCard(
              icon: Icons.timer,
              label: 'Tiempo activo',
              value: formatDuration(seconds),
              color: const Color(0xFFC2560C)),
        ]),
        title('Tu semana'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: WeekChart(stepsByDay: week),
          ),
        ),
        title('Logros'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (name, icon, done) in achievements)
            Chip(
              avatar: Icon(done ? icon : Icons.lock_outline,
                  color: done ? AppColors.orange : theme.colorScheme.outline),
              label: Text(done ? name : '$name (pendiente)'),
            ),
        ]),
        title('Entrenamientos recientes'),
        if (_workouts.isEmpty)
          const Text('Aún no tienes entrenamientos. ¡Empieza el primero!'),
        for (final w in _workouts.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.directions_run),
                title: Text(formatDate(w.date)),
                subtitle: Text(
                    '${w.steps} pasos · ${formatDistance(w.meters)}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(DetailScreen(workout: w)),
              ),
            ),
          ),
      ],
    );
  }
}
