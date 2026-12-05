import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

class AuthResult {
  const AuthResult(this.success, this.message);
  final bool success;
  final String message;
}

class AuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// false si el equipo no tiene lector biométrico.
  Future<bool> hasBiometricHardware() async {
    try {
      return await _auth.canCheckBiometrics;
    } catch (e) {
      debugPrint('Biometría no disponible: $e');
      return false;
    }
  }

  /// Con [biometricOnly] en false se permite el PIN/patrón del equipo
  /// (solo se usa en teléfonos sin lector).
  Future<AuthResult> authenticate({required bool biometricOnly}) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'Confirma tu identidad para abrir tu perfil',
        biometricOnly: biometricOnly,
        persistAcrossBackgrounding: true,
      );
      return ok
          ? const AuthResult(true, 'Identidad verificada')
          : const AuthResult(false, 'Huella no reconocida. Intenta de nuevo.');
    } on LocalAuthException catch (e) {
      return AuthResult(false, _describe(e.code));
    } catch (e) {
      debugPrint('Error de autenticación: $e');
      return const AuthResult(false, 'No se pudo iniciar la autenticación.');
    }
  }

  String _describe(LocalAuthExceptionCode code) {
    switch (code) {
      case LocalAuthExceptionCode.noBiometricsEnrolled:
        return 'No hay huellas registradas. Agrega una en Ajustes > Seguridad.';
      case LocalAuthExceptionCode.noCredentialsSet:
        return 'Configura un bloqueo de pantalla y una huella en Ajustes.';
      case LocalAuthExceptionCode.temporaryLockout:
        return 'Demasiados intentos. Espera unos segundos.';
      case LocalAuthExceptionCode.biometricLockout:
        return 'Lector bloqueado. Desbloquea el teléfono con tu PIN.';
      case LocalAuthExceptionCode.userCanceled:
        return 'Autenticación cancelada.';
      default:
        return 'No se pudo autenticar. Intenta de nuevo.';
    }
  }
}
