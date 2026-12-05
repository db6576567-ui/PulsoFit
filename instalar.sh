#!/bin/sh
set -e
cd "$(dirname "$0")"
flutter create --platforms=android --org mx.edu.upfim --project-name fitness_app .
GRADLE=android/app/build.gradle.kts
grep -q androidx.appcompat "$GRADLE" ||
  printf '\ndependencies { implementation("androidx.appcompat:appcompat:1.7.0") }\n' >> "$GRADLE"
flutter pub get
