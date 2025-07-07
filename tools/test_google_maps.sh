#!/bin/bash

# Google Maps Diagnostic Script
echo "🗺️  Google Maps Configuration Diagnostic"
echo "========================================"

DRIVER_DIR="/Users/sushil/SushilData/Workspace/Workspace-weego/weego_frontend/driver"
cd "$DRIVER_DIR"

echo "1. Checking Android Manifest API Key..."
if grep -q "com.google.android.geo.API_KEY" android/app/src/main/AndroidManifest.xml; then
    echo "   ✅ Google Maps API key found in AndroidManifest.xml"
    API_KEY=$(grep -o 'android:value="[^"]*"' android/app/src/main/AndroidManifest.xml | head -1 | sed 's/android:value="//g' | sed 's/"//g')
    echo "   📱 API Key: ${API_KEY:0:20}..."
else
    echo "   ❌ Google Maps API key NOT found in AndroidManifest.xml"
fi

echo
echo "2. Checking permissions..."
REQUIRED_PERMS=("ACCESS_FINE_LOCATION" "ACCESS_COARSE_LOCATION" "INTERNET" "ACCESS_NETWORK_STATE")
for perm in "${REQUIRED_PERMS[@]}"; do
    if grep -q "$perm" android/app/src/main/AndroidManifest.xml; then
        echo "   ✅ $perm permission found"
    else
        echo "   ❌ $perm permission missing"
    fi
done

echo
echo "3. Checking dependencies..."
echo "   📦 pubspec.yaml dependencies:"
grep -E "(google_maps_flutter|google_navigation_flutter|geolocator)" pubspec.yaml | sed 's/^/      /'

echo
echo "4. Checking build.gradle configuration..."
if grep -q "play-services-maps" android/app/build.gradle; then
    echo "   ✅ Google Play Services Maps dependency found"
else
    echo "   ⚠️  Google Play Services Maps dependency not found"
fi

if grep -v "^//" android/app/build.gradle | grep -q "exclude.*play-services-maps"; then
    echo "   ❌ play-services-maps is being excluded (this will break Google Maps)"
else
    echo "   ✅ play-services-maps is not being excluded"
fi

echo
echo "5. Checking network security config..."
if [ -f "android/app/src/main/res/xml/network_security_config.xml" ]; then
    echo "   ✅ Network security config found"
else
    echo "   ⚠️  Network security config not found"
fi

echo
echo "6. Common troubleshooting tips:"
echo "   💡 Enable developer options and check ADB logs during map loading"
echo "   💡 Ensure device has Google Play Services installed"
echo "   💡 Check internet connectivity"
echo "   💡 Verify API key has Maps SDK for Android enabled"
echo "   💡 Check API key restrictions (if any)"

echo
echo "🚀 Run: flutter clean && flutter pub get && flutter run"
echo "📱 Check logs with: flutter logs"