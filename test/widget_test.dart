import 'package:fitness_app/core/motion_analyzer.dart';
import 'package:fitness_app/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Validación de contraseña y correo', () {
    expect(isStrongPassword('abc'), isFalse);
    expect(isStrongPassword('Fitness2026'), isTrue);
    expect(isValidEmail('ana@correo.com'), isTrue);
    expect(isValidEmail('ana@correo'), isFalse);
  });

  test('El teléfono quieto se clasifica como descanso', () {
    final a = MotionAnalyzer();
    for (var t = 0; t < 2000; t += 20) {
      a.add(t, 0, 0, MotionAnalyzer.gravity);
    }
    expect(a.intensity, Intensity.rest);
    expect(a.cadence, 0);
  });

  test('Clasificación por umbrales', () {
    expect(MotionAnalyzer.classify(2), Intensity.walk);
    expect(MotionAnalyzer.classify(6), Intensity.jog);
  });

  test('El podómetro acumula diferencias y omite las pausas', () {
    final s = StepAccumulator()
      ..add(1000)
      ..add(1010);
    s.pause();
    s
      ..add(1100)
      ..add(1105);
    expect(s.total, 15);
  });
}
