import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../core/motion_analyzer.dart';
import '../models/profile.dart';
import '../models/workout.dart';
import '../services/screen_service.dart';
import 'location_controller.dart';
import 'motion_controller.dart';

enum WorkoutState { ready, running, paused }

class WorkoutController extends ChangeNotifier {
  WorkoutController(this.profile) {
    motion.addListener(notifyListeners);
    gps = LocationController(onPosition: _onPosition);
    gps.addListener(notifyListeners);
  }

  late final LocationController gps;

  final Profile profile;
  final MotionController motion = MotionController();

  WorkoutState state = WorkoutState.ready;
  bool pausedByBackground = false;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  DateTime? _startedAt;
  Position? _lastPosition;

  final List<List<LatLng>> route = [];
  LatLng? get current => gps.current;
  double? get accuracy => gps.accuracy;
  double gpsMeters = 0;
  double speedKmh = 0;
  double maxSpeedKmh = 0;
  double calories = 0;

  int get seconds => _stopwatch.elapsed.inSeconds;
  int get steps => motion.steps;
  double get stepMeters => steps * profile.strideMeters;
  bool get hasData => seconds > 0;

  void start() {
    if (state == WorkoutState.running) return;
    _startedAt ??= DateTime.now();
    state = WorkoutState.running;
    pausedByBackground = false;
    _stopwatch.start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    motion.start();
    _lastPosition = null;
    route.add([]); // cada reanudación abre un tramo nuevo
    gps.start();
    ScreenService.keepOn(true);
    notifyListeners();
  }

  void _tick() {
    // Gasto estimado: MET x peso (kg) x horas.
    final met = switch (motion.analyzer.intensity) {
      Intensity.rest => 1.5,
      Intensity.walk => 3.5,
      Intensity.jog => 8.0,
    };
    calories += met * profile.weightKg / 3600;
    notifyListeners();
  }

  void _onPosition(Position p) {
    // En vista previa solo se muestra la posición; no se registra ruta.
    if (state != WorkoutState.running) return;
    // Lecturas muy imprecisas no se suman a la ruta.
    if (p.accuracy <= 30) {
      final last = _lastPosition;
      if (last == null) {
        route.last.add(LatLng(p.latitude, p.longitude));
        _lastPosition = p;
      } else {
        final d = Geolocator.distanceBetween(
            last.latitude, last.longitude, p.latitude, p.longitude);
        if (d >= 4) {
          gpsMeters += d;
          route.last.add(LatLng(p.latitude, p.longitude));
          _lastPosition = p;
        }
      }
      speedKmh = p.speed > 0.4 ? p.speed * 3.6 : 0;
      if (speedKmh > maxSpeedKmh) maxSpeedKmh = speedKmh;
    }
  }

  void pause({bool byBackground = false}) {
    if (state != WorkoutState.running) return;
    state = WorkoutState.paused;
    pausedByBackground = byBackground;
    _release();
    notifyListeners();
  }

  void _release() {
    _stopwatch.stop();
    _ticker?.cancel();
    gps.stop();
    speedKmh = 0;
    motion.stop();
    ScreenService.keepOn(false);
  }

  Workout buildWorkout() => Workout(
        date: _startedAt ?? DateTime.now(),
        seconds: seconds,
        steps: steps,
        gpsMeters: gpsMeters,
        stepMeters: stepMeters,
        maxSpeedKmh: maxSpeedKmh,
        calories: calories,
        turns: motion.turns,
        route: [
          for (final s in route)
            if (s.isNotEmpty) List.of(s)
        ],
      );

  @override
  void dispose() {
    motion.removeListener(notifyListeners);
    gps.removeListener(notifyListeners);
    _release();
    motion.dispose();
    gps.dispose();
    super.dispose();
  }
}
