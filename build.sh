#!/bin/bash

set -e

echo "Stopping Gradle processes..."
pkill -f GradleDaemon || true
pkill -f gradle || true

echo "Removing Android Gradle cache..."
rm -rf android/.gradle

echo "Cleaning Flutter..."
flutter clean

echo "Getting dependencies..."
flutter pub get

echo "Building signed release APK..."
flutter build apk --release

echo "Build completed successfully!"
echo "APK: build/app/outputs/flutter-apk/app-release.apk"
