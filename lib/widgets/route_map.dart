import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Mapa interactivo (OpenStreetMap, no requiere API key).
class RouteMap extends StatefulWidget {
  const RouteMap({
    super.key,
    required this.route,
    this.current,
    this.accuracy,
    this.follow = false,
  });

  final List<List<LatLng>> route;
  final LatLng? current;
  final double? accuracy;
  final bool follow;

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> {
  final MapController _map = MapController();
  bool _ready = false;
  late bool _follow = widget.follow;

  @override
  void didUpdateWidget(RouteMap old) {
    super.didUpdateWidget(old);
    final c = widget.current;
    if (_ready && _follow && c != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _map.move(c, 17);
      });
    }
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final points = [for (final s in widget.route) ...s];
    final start = points.isEmpty ? null : points.first;
    final end = widget.current ?? (points.isEmpty ? null : points.last);
    // Nunca se muestra un lugar inventado: se espera la posición real.
    if (end == null) {
      _ready = false;
      return const Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Buscando tu ubicación…'),
        ]),
      );
    }

    return Stack(
      children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: end,
            initialZoom: 16,
            // En el historial se encuadra la ruta completa.
            initialCameraFit: !widget.follow && points.length > 1
                ? CameraFit.coordinates(
                    coordinates: points,
                    padding: const EdgeInsets.all(40),
                    maxZoom: 17,
                  )
                : null,
            onMapReady: () => _ready = true,
            onPositionChanged: (_, hasGesture) {
              if (hasGesture && _follow) setState(() => _follow = false);
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'mx.edu.upfim.fitness_app',
            ),
            PolylineLayer(
              polylines: [
                for (final segment in widget.route)
                  if (segment.length > 1)
                    Polyline(
                        points: List.of(segment),
                        strokeWidth: 6,
                        color: color),
              ],
            ),
            if (widget.current != null && widget.accuracy != null)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: widget.current!,
                    radius: widget.accuracy!,
                    useRadiusInMeter: true,
                    color: color.withValues(alpha: 0.15),
                    borderColor: color,
                    borderStrokeWidth: 1,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                if (start != null)
                  Marker(
                    point: start,
                    child: const Icon(Icons.trip_origin, color: Colors.green),
                  ),
                  Marker(
                    point: end,
                    width: 36,
                    height: 36,
                    child: const Icon(Icons.my_location,
                        color: Colors.deepOrange, size: 30),
                  ),
              ],
            ),
            const SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors')),
          ],
        ),
        if (widget.follow && !_follow)
          Positioned(
            right: 12,
            top: 12,
            child: FloatingActionButton.small(
              heroTag: null,
              tooltip: 'Centrar en mi posición',
              onPressed: () {
                setState(() => _follow = true);
                if (widget.current != null) _map.move(widget.current!, 17);
              },
              child: const Icon(Icons.center_focus_strong),
            ),
          ),
      ],
    );
  }
}
