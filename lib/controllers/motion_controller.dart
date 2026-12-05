import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../core/motion_analyzer.dart';

enum SensorStatus { waiting, active, unavailable, denied }

/// Acelerómetro, giroscopio y podómetro. [start] suscribe y [stop] libera.
class MotionController extends ChangeNotifier {
  final MotionAnalyzer analyzer = MotionAnalyzer();
  final StepAccumulator stepCounter = StepAccumulator();

  StreamSubscription<AccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  StreamSubscription<StepCount>? _stepSub;
  Timer? _watchdog;

  final Stopwatch _clock = Stopwatch()..start();
  int _lastNotify = 0;
  int? _lastGyroUs;
  bool _running = false;
  bool _disposed = false;
  int _generation = 0;

  SensorStatus accStatus = SensorStatus.waiting;
  SensorStatus gyroStatus = SensorStatus.waiting;
  SensorStatus stepStatus = SensorStatus.waiting;

  double ax = 0, ay = 0, az = 0; // m/s²
  double gx = 0, gy = 0, gz = 0; // rad/s
  double tiltFront = 0, tiltSide = 0; // inclinación en grados
  double heading = 0; // grados girados sobre el eje vertical
  int turns = 0;
  double _turnAccumulator = 0;
  final List<double> history = []; // para la gráfica en vivo

  bool get running => _running;
  int get steps => stepCounter.total;

  Future<void> start() async {
    if (_running || _disposed) return;
    _running = true;
    final generation = ++_generation;
    const period = SensorInterval.gameInterval;

    try {
      _accSub = accelerometerEventStream(samplingPeriod: period).listen(
        _onAccelerometer,
        onError: (Object e) {
          accStatus = SensorStatus.unavailable;
          _notify(force: true);
        },
        cancelOnError: true,
      );
    } catch (e) {
      accStatus = SensorStatus.unavailable;
    }
    try {
      _gyroSub = gyroscopeEventStream(samplingPeriod: period).listen(
        _onGyroscope,
        onError: (Object e) {
          gyroStatus = SensorStatus.unavailable;
          _notify(force: true);
        },
        cancelOnError: true,
      );
    } catch (e) {
      gyroStatus = SensorStatus.unavailable;
    }

    // Si no llega ningún dato, el equipo no tiene el sensor.
    _watchdog = Timer(const Duration(seconds: 3), () {
      if (accStatus == SensorStatus.waiting) {
        accStatus = SensorStatus.unavailable;
      }
      if (gyroStatus == SensorStatus.waiting) {
        gyroStatus = SensorStatus.unavailable;
      }
      _notify(force: true);
    });

    bool granted = false;
    try {
      granted = await Permission.activityRecognition.isGranted;
    } catch (e) {
      debugPrint('Permiso de actividad: $e');
    }
    // Pudo llamarse a stop() mientras se consultaba el permiso.
    if (generation != _generation || !_running) return;
    if (!granted) {
      stepStatus = SensorStatus.denied;
    } else {
      stepStatus = SensorStatus.waiting;
      _stepSub = Pedometer.stepCountStream.listen(
        (event) {
          stepStatus = SensorStatus.active;
          stepCounter.add(event.steps);
          _notify(force: true);
        },
        onError: (Object e) {
          stepStatus = SensorStatus.unavailable;
          _notify(force: true);
        },
        cancelOnError: true,
      );
    }
    debugPrint('Sensores ACTIVOS');
    _notify(force: true);
  }

  void _onAccelerometer(AccelerometerEvent e) {
    accStatus = SensorStatus.active;
    ax = e.x;
    ay = e.y;
    az = e.z;
    analyzer.add(_clock.elapsedMilliseconds, ax, ay, az);
    tiltFront = atan2(ay, az) * 180 / pi;
    tiltSide = atan2(-ax, sqrt(ay * ay + az * az)) * 180 / pi;
    _notify();
  }

  void _onGyroscope(GyroscopeEvent e) {
    gyroStatus = SensorStatus.active;
    gx = e.x;
    gy = e.y;
    gz = e.z;
    final now = _clock.elapsedMicroseconds;
    final last = _lastGyroUs;
    _lastGyroUs = now;
    final norm = sqrt(ax * ax + ay * ay + az * az);
    if (last != null && norm > 1) {
      // Proyección sobre la gravedad: giro corporal en cualquier posición.
      final yawRate = (gx * ax + gy * ay + gz * az) / norm;
      final delta = yawRate * (now - last) / 1e6 * 180 / pi;
      if (yawRate.abs() > 0.35) {
        heading = (heading + delta) % 360;
        _turnAccumulator += delta;
        if (_turnAccumulator.abs() >= 75) {
          turns++;
          _turnAccumulator = 0;
        }
      } else {
        _turnAccumulator *= 0.98;
      }
    }
    _notify();
  }

  /// Limita los redibujados a ~10 por segundo.
  void _notify({bool force = false}) {
    if (_disposed) return;
    final now = _clock.elapsedMilliseconds;
    if (!force && now - _lastNotify < 100) return;
    if (now - _lastNotify >= 100) {
      history.add(analyzer.level);
      if (history.length > 60) history.removeAt(0);
    }
    _lastNotify = now;
    notifyListeners();
  }

  void stop() {
    if (!_running) return;
    _running = false;
    _generation++;
    _watchdog?.cancel();
    _accSub?.cancel();
    _gyroSub?.cancel();
    _stepSub?.cancel();
    _accSub = null;
    _gyroSub = null;
    _stepSub = null;
    _lastGyroUs = null;
    stepCounter.pause();
    analyzer.reset();
    debugPrint('Sensores LIBERADOS');
    _notify(force: true);
  }

  @override
  void dispose() {
    stop();
    _disposed = true;
    super.dispose();
  }
}
