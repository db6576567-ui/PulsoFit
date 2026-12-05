import 'package:latlong2/latlong.dart';

class Workout {
  Workout({
    required this.date,
    required this.seconds,
    required this.steps,
    required this.gpsMeters,
    required this.stepMeters,
    required this.maxSpeedKmh,
    required this.calories,
    required this.turns,
    required this.route,
  });

  final DateTime date;
  final int seconds;
  final int steps;
  final double gpsMeters;
  final double stepMeters;
  final double maxSpeedKmh;
  final double calories;
  final int turns;

  /// Tramos de la ruta: cada pausa abre un tramo nuevo.
  final List<List<LatLng>> route;

  /// Distancia GPS; si no hubo señal, la estimada por pasos.
  double get meters => gpsMeters > 0 ? gpsMeters : stepMeters;
  double get avgSpeedKmh => seconds == 0 ? 0 : meters / seconds * 3.6;

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'seconds': seconds,
        'steps': steps,
        'gpsMeters': gpsMeters,
        'stepMeters': stepMeters,
        'maxSpeedKmh': maxSpeedKmh,
        'calories': calories,
        'turns': turns,
        'route': [
          for (final segment in route)
            [
              for (final p in segment) [p.latitude, p.longitude]
            ]
        ],
      };

  factory Workout.fromJson(Map<String, dynamic> j) => Workout(
        date: DateTime.parse(j['date'] as String),
        seconds: j['seconds'] as int,
        steps: j['steps'] as int,
        gpsMeters: (j['gpsMeters'] as num).toDouble(),
        stepMeters: (j['stepMeters'] as num).toDouble(),
        maxSpeedKmh: (j['maxSpeedKmh'] as num).toDouble(),
        calories: (j['calories'] as num).toDouble(),
        turns: j['turns'] as int,
        route: [
          for (final segment in j['route'] as List)
            [
              for (final p in segment as List)
                LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble())
            ]
        ],
      );
}
