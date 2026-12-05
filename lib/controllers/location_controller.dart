import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Ubicación real del dispositivo. [start] suscribe y [stop] libera el GPS.
class LocationController extends ChangeNotifier {
  LocationController({this.onPosition});

  final void Function(Position position)? onPosition;

  StreamSubscription<Position>? _sub;
  int _generation = 0;
  bool _disposed = false;

  LatLng? current;
  double? accuracy;
  String? message; // aviso para el usuario

  bool get active => _sub != null;

  Future<void> start() async {
    if (_sub != null || _disposed) return;
    final generation = ++_generation;
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      final permission = await Geolocator.checkPermission();
      if (generation != _generation) return;
      if (!enabled) {
        message = 'El GPS está apagado. Enciéndelo y toca Reintentar.';
        return;
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        message = 'Falta el permiso de ubicación.';
        return;
      }
      final precision = await Geolocator.getLocationAccuracy();
      // Otra llamada a start() o stop() deja sin efecto a esta.
      if (generation != _generation || _sub != null) return;
      message = precision == LocationAccuracyStatus.reduced
          ? 'Solo diste ubicación aproximada. Activa "Ubicación precisa" '
              'en los ajustes de la app.'
          : null;
      _sub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
          distanceFilter: 0,
        ),
      ).listen(
        (p) {
          current = LatLng(p.latitude, p.longitude);
          accuracy = p.accuracy;
          onPosition?.call(p);
          _notify();
        },
        onError: (Object e) {
          message = 'Sin señal GPS. Revisa la ubicación y toca Reintentar.';
          _sub?.cancel();
          _sub = null;
          _notify();
        },
      );
    } catch (e) {
      debugPrint('GPS: $e');
      message = 'No se pudo usar el GPS.';
    } finally {
      _notify();
    }
  }

  void stop() {
    _generation++;
    _sub?.cancel();
    _sub = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _sub?.cancel();
    _sub = null;
    super.dispose();
  }
}
