import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../controllers/location_controller.dart';
import '../core/permissions.dart';
import '../widgets/route_map.dart';

/// Mi ubicación en tiempo real.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with WidgetsBindingObserver {
  final LocationController _gps = LocationController();
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _connect());
  }

  Future<void> _connect() async {
    if (_asking || !mounted) return;
    _asking = true;
    try {
      await ensureLocationPermission(context);
      if (mounted) {
        _gps.stop();
        await _gps.start();
      }
    } catch (e) {
      debugPrint('Mapa: $e');
    } finally {
      _asking = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _gps.stop();
    } else if (state == AppLifecycleState.resumed) {
      _gps.start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _gps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _gps,
      builder: (context, _) {
        final p = _gps.current;
        return Column(children: [
          Expanded(
            child: RouteMap(
                route: const [],
                current: p,
                accuracy: _gps.accuracy,
                follow: true),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: ListTile(
                leading: Icon(_gps.active ? Icons.gps_fixed : Icons.gps_off),
                title: Text(p == null
                    ? 'Esperando señal GPS'
                    : 'Lat ${p.latitude.toStringAsFixed(6)}\n'
                        'Lon ${p.longitude.toStringAsFixed(6)}'),
                subtitle: Text(_gps.message ??
                    (_gps.accuracy == null
                        ? 'Al aire libre la señal llega más rápido.'
                        : 'Precisión: ±${_gps.accuracy!.round()} m')),
                trailing: IconButton(
                    tooltip: 'Reintentar',
                    icon: const Icon(Icons.refresh),
                    onPressed: _connect),
                onLongPress: Geolocator.openAppSettings,
              ),
            ),
          ),
        ]);
      },
    );
  }
}
