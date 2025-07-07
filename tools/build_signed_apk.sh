#!/bin/bash

# Build script for generating signed APKs
# Usage: ./build_signed_apk.sh [flavor] [build_type]
# Example: ./build_signed_apk.sh qa release

set -e

# Default values
FLAVOR=${1:-qa}
BUILD_TYPE=${2:-release}
APP_DIR="driver"

echo "🚀 Building signed APK for $APP_DIR"
echo "📱 Flavor: $FLAVOR"
echo "🔧 Build Type: $BUILD_TYPE"

# Navigate to app directory
cd "$APP_DIR"

# Clean previous builds
echo "🧹 Cleaning previous builds..."
flutter clean
flutter pub get

# Ensure keystore file exists
KEYSTORE_PATH="android/keystore.properties"
if [ ! -f "$KEYSTORE_PATH" ]; then
    echo "❌ Error: keystore.properties not found at $KEYSTORE_PATH"
    echo "Please create the keystore.properties file with proper signing configuration"
    exit 1
fi

# Check if keystore JKS file exists
KEYSTORE_JKS="keystores/qa/driver_qa_key.jks"
if [ ! -f "$KEYSTORE_JKS" ]; then
    echo "❌ Error: Keystore file not found at $KEYSTORE_JKS"
    echo "Please ensure the keystore file exists"
    exit 1
fi

# Build the APK
echo "🔨 Building APK..."
flutter build apk --flavor=$FLAVOR --$BUILD_TYPE --verbose

# Check if build was successful
if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
    
    # Find the generated APK
    APK_PATH=$(find build/app/outputs/flutter-apk -name "*.apk" | head -1)
    
    if [ -n "$APK_PATH" ]; then
        echo "📦 APK generated: $APK_PATH"
        
        # Show APK info
        echo "📊 APK Information:"
        ls -lh "$APK_PATH"
        
        # Optional: Install on connected device
        read -p "🔌 Install on connected device? (y/n): " install_choice
        if [ "$install_choice" = "y" ] || [ "$install_choice" = "Y" ]; then
            echo "📲 Installing APK..."
            flutter install --flavor=$FLAVOR
        fi
    else
        echo "❌ APK file not found in build output"
        exit 1
    fi
else
    echo "❌ Build failed!"
    exit 1
fi

echo "🎉 Process completed!"