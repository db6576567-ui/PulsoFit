# PulsoFit — Proyecto Final Parcial 3 (Flutter + Android Studio)

## Versión 1.1: cómo actualizar un proyecto ya instalado
Copia `lib`, `test`, `pubspec.yaml` y `LEEME.md` sobre tu carpeta `fitness_app` y acepta
reemplazar. En la Terminal: `flutter pub get`, detén la app y vuelve a pulsar Run.

Novedades: registro de datos antes de entrar, pestaña Mapa con tu ubicación real, GPS visible
antes de iniciar el entrenamiento, nuevos colores, meta diaria, logros y recientes.
La contraseña solo se usa para entrar en teléfonos sin lector de huella.

## Instalación
Requisitos: Flutter **3.38 o superior** (`flutter --version`; si es menor, `flutter upgrade`),
Android Studio con el plugin de Flutter, internet y un **teléfono Android físico**.

1. Descomprime el ZIP en una ruta corta, sin acentos (ej. `C:\proyectos\fitness_app`).
2. Ejecuta `instalar.bat` (Windows) o `sh instalar.sh` (Mac/Linux).
   Genera los archivos de Gradle sin reemplazar el código incluido.
3. Android Studio > Open > carpeta `fitness_app`.
4. En el teléfono activa *Opciones de desarrollador > Depuración USB* y conéctalo.
5. Pulsa Run (o `flutter run`). La primera compilación tarda varios minutos.
6. APK para entregar: `flutter build apk --release` →
   `build/app/outputs/flutter-apk/app-release.apk`
7. Pruebas: `flutter test`

Antes de abrir la app registra una huella en el teléfono (Ajustes > Seguridad).

## Cumplimiento de la rúbrica
| Requisito | Dónde se ve | Archivo |
|---|---|---|
| RF-01 Huella con alertas de éxito/fallo | Pantalla de acceso | services/auth_service.dart |
| RF-02 Podómetro acumulativo | Inicio y Entrenamiento | controllers/motion_controller.dart |
| RF-03 Acelerómetro X,Y,Z e intensidad | Sensores | core/motion_analyzer.dart |
| RF-04 Giroscopio e inclinación | Sensores | controllers/motion_controller.dart |
| RF-05 GPS, mapa, ruta, velocidad | Entrenamiento | controllers/workout_controller.dart |
| RF-06 Historial local (SharedPreferences) | Historial | services/storage_service.dart |
| RNF-01 Liberar listeners | Al pausar, cambiar de pestaña o salir | screens/, controllers/ |
| RNF-02 Permisos con diálogo previo | Acceso y al iniciar | core/permissions.dart |
| RNF-03 UI adaptable y gráficas | Tema claro/oscuro, vertical/horizontal | widgets/ |
| RNF-04 Sensores ausentes | Avisos en pantalla | controllers/motion_controller.dart |

## Arquitectura (capas)
`models` (datos) → `services` (huella, almacenamiento, pantalla) → `controllers`
(estado con ChangeNotifier) → `screens` y `widgets` (interfaz). `core` tiene la lógica pura.

## Guion para la demostración (3-4 min)
1. Intenta con un dedo no registrado (alerta de fallo) y luego con el correcto.
2. Registro: nombre, correo, estatura, peso y contraseña. Mapa: muestra tu ubicación.
3. Sensores: deja el teléfono quieto (Descanso), camina, agita; gíralo para ver giroscopio.
4. Inicio > Nuevo entrenamiento > Iniciar: muestra los diálogos de permisos.
5. Camina **al aire libre** 2-3 minutos con la pantalla encendida y la app abierta.
6. Manda la app a segundo plano y regresa (en la consola: `Sensores LIBERADOS` / `ACTIVOS`).
7. Terminar > Guardar. Abre Historial y muestra la ruta.

## Decisiones que conviene saber explicar
- En segundo plano se pausa todo (lo pide la tarea y RNF-01), así que no se solicita
  ubicación en segundo plano. La pantalla se mantiene encendida durante el entrenamiento.
- Pasos: Android entrega el total desde el encendido; se suman diferencias. Puede tardar
  unos segundos en actualizar y no contar los primeros pasos.
- Intensidad: RMS de (|aceleración| − gravedad) en 2 s. < 0.8 descanso, < 4 caminata,
  mayor: trote. Los umbrales se pueden ajustar en `motion_analyzer.dart`.
- Distancia por pasos = pasos × (estatura × 0.415). Las calorías son una estimación.
- Teléfonos sin lector de huella: se pide la contraseña de la cuenta.

## Problemas comunes
- **Mapa gris:** falta internet.
- **No cuenta pasos:** revisa el permiso "Actividad física"; los emuladores no sirven para esto.
- **Sin ruta:** prueba al aire libre; se descartan lecturas con error mayor a 30 m.
- **Error de versión de Gradle/Kotlin/compileSdk:** actualiza Flutter (`flutter upgrade`),
  descomprime de nuevo el ZIP en otra carpeta y ejecuta el instalador.
