import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

/// Diálogo informativo previo a cualquier solicitud de permiso.
Future<bool> showRationale(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  String accept = 'Continuar',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(icon, size: 36),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ahora no')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true), child: Text(accept)),
      ],
    ),
  );
  return result ?? false;
}

Future<bool> ensureActivityPermission(BuildContext context) async {
  var status = await Permission.activityRecognition.status;
  if (status.isGranted) return true;
  if (!context.mounted) return false;
  final accepted = await showRationale(
    context,
    icon: Icons.directions_walk,
    title: 'Actividad física',
    message: 'Se necesita para contar tus pasos con el podómetro.',
  );
  if (!accepted) return false;
  status = await Permission.activityRecognition.request();
  if (status.isPermanentlyDenied && context.mounted) {
    final open = await showRationale(
      context,
      icon: Icons.settings,
      title: 'Permiso bloqueado',
      message: 'Activa "Actividad física" en los ajustes de la app.',
      accept: 'Abrir ajustes',
    );
    if (open) await openAppSettings();
  }
  return status.isGranted;
}

Future<bool> ensureLocationPermission(BuildContext context) async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    if (!context.mounted) return false;
    final open = await showRationale(
      context,
      icon: Icons.location_off,
      title: 'GPS apagado',
      message: 'Enciende la ubicación para trazar tu recorrido.',
      accept: 'Abrir ajustes',
    );
    if (open) await Geolocator.openLocationSettings();
    if (!await Geolocator.isLocationServiceEnabled()) return false;
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    if (!context.mounted) return false;
    final accepted = await showRationale(
      context,
      icon: Icons.location_on,
      title: 'Ubicación',
      message: 'Se usa para dibujar tu ruta y calcular distancia y velocidad. '
          'Solo se registra con la app abierta.',
    );
    if (!accepted) return false;
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    if (!context.mounted) return false;
    final open = await showRationale(
      context,
      icon: Icons.settings,
      title: 'Permiso bloqueado',
      message: 'Activa la ubicación en los ajustes de la app.',
      accept: 'Abrir ajustes',
    );
    if (open) await openAppSettings();
    return false;
  }
  return permission == LocationPermission.always ||
      permission == LocationPermission.whileInUse;
}
