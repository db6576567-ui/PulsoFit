@echo off
cd /d "%~dp0"
echo Generando archivos de Android para tu version de Flutter...
call flutter create --platforms=android --org mx.edu.upfim --project-name fitness_app .
if errorlevel 1 goto error
findstr /c:"androidx.appcompat" android\app\build.gradle.kts >nul
if not errorlevel 1 goto deps
echo.>>android\app\build.gradle.kts
echo dependencies { implementation("androidx.appcompat:appcompat:1.7.0") }>>android\app\build.gradle.kts
:deps
call flutter pub get
if errorlevel 1 goto error
echo.
echo LISTO. Abre esta carpeta en Android Studio y ejecuta en tu telefono.
pause
exit /b 0
:error
echo.
echo Algo fallo. Copia el mensaje de arriba para revisarlo.
pause
exit /b 1
