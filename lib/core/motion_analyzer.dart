import 'dart:math';

enum Intensity {
  rest('Descanso'),
  walk('Caminata'),
  jog('Trote');

  const Intensity(this.label);
  final String label;
}

/// Lógica pura (sin Flutter) para clasificar el movimiento y detectar zancadas.
class MotionAnalyzer {
  static const gravity = 9.80665;
  static const walkThreshold = 0.8; // m/s²
  static const jogThreshold = 4.0; // m/s²
  static const stridePeak = 1.5; // m/s²
  static const _windowMs = 2000;
  static const _minStrideMs = 280;

  final List<(int, double)> _window = [];
  final List<int> _strides = [];
  bool _above = false;

  double level = 0; // RMS de la aceleración sin gravedad
  Intensity intensity = Intensity.rest;
  int cadence = 0; // zancadas por minuto

  /// [timeMs] debe ser creciente; x, y, z en m/s² (incluyen gravedad).
  void add(int timeMs, double x, double y, double z) {
    final dynamicAcc = sqrt(x * x + y * y + z * z) - gravity;
    _window.add((timeMs, dynamicAcc));
    _window.removeWhere((s) => timeMs - s.$1 > _windowMs);

    final sum = _window.fold<double>(0, (a, s) => a + s.$2 * s.$2);
    level = sqrt(sum / _window.length);
    intensity = classify(level);

    if (dynamicAcc > stridePeak && !_above) {
      if (_strides.isEmpty || timeMs - _strides.last >= _minStrideMs) {
        _strides.add(timeMs);
      }
      _above = true;
    } else if (dynamicAcc < stridePeak / 2) {
      _above = false;
    }
    _strides.removeWhere((t) => timeMs - t > 6000);
    cadence = _strides.length < 2
        ? 0
        : (60000 * (_strides.length - 1) / (_strides.last - _strides.first))
            .round();
  }

  static Intensity classify(double rms) {
    if (rms < walkThreshold) return Intensity.rest;
    if (rms < jogThreshold) return Intensity.walk;
    return Intensity.jog;
  }

  void reset() {
    _window.clear();
    _strides.clear();
    _above = false;
    level = 0;
    cadence = 0;
    intensity = Intensity.rest;
  }
}

/// Acumula los pasos de la sesión a partir del contador del sistema,
/// que entrega el total desde que se encendió el teléfono.
class StepAccumulator {
  int? _last;
  int total = 0;

  void add(int sinceBoot) {
    final last = _last;
    if (last != null && sinceBoot >= last) total += sinceBoot - last;
    _last = sinceBoot;
  }

  /// Se llama al pausar: lo caminado en pausa no se cuenta.
  void pause() => _last = null;
}
