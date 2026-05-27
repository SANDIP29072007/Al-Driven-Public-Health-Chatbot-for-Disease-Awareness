#!/bin/bash
# Swasthya Mitra Multi-platform Build Automator

echo "=================================================="
echo "Starting Swasthya Mitra Production Builds..."
echo "=================================================="

# Move to frontend folder
cd ../frontend || exit

echo "1. Cleaning previous build files..."
flutter clean

echo "2. Fetching project dependencies..."
flutter pub get

echo "3. Building Flutter Web Production Files..."
flutter build web --release

echo "4. Building Android Release Bundle (AAB/APK) optional..."
# flutter build appbundle --release

echo "=================================================="
echo "Build pipeline completed successfully!"
echo "Outputs generated under frontend/build/web"
echo "=================================================="
