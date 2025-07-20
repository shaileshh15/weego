# Parent App GitHub Configuration Guide

## Required GitHub Secrets

### Firebase Configuration
```
FIREBASE_PARENT_APP_ID
- Description: Firebase App ID for Parent app
- Value: Get from Firebase Console > Project Settings > General > Your apps > Parent App
- Example: 1:123456789:android:abcdef123456

FIREBASE_SERVICE_ACCOUNT_KEY
- Description: Firebase service account JSON (shared between apps)
- Value: Complete JSON content from Firebase Console > Project Settings > Service Accounts
- Generate new private key and copy entire JSON content
```

### Android Signing Keys (Environment-specific)

#### QA Environment
```
ANDROID_PARENT_STORE_PASSWORD_QA
- Description: Keystore password for QA builds
- Value: Password for parent_qa_key.jks

ANDROID_PARENT_KEY_ALIAS_QA
- Description: Key alias for QA builds
- Value: Key alias name (e.g., "parent_qa_key")

ANDROID_PARENT_KEY_PASSWORD_QA
- Description: Key password for QA builds
- Value: Password for the key alias
```

#### Staging Environment
```
ANDROID_PARENT_STORE_PASSWORD_STAGING
ANDROID_PARENT_KEY_ALIAS_STAGING
ANDROID_PARENT_KEY_PASSWORD_STAGING
```

#### Production Environment
```
ANDROID_PARENT_STORE_PASSWORD_PRODUCTION
ANDROID_PARENT_KEY_ALIAS_PRODUCTION
ANDROID_PARENT_KEY_PASSWORD_PRODUCTION
```

### Google Play Store
```
GOOGLE_PLAY_PARENT_SERVICE_ACCOUNT
- Description: Google Play Console service account JSON for Parent app
- Value: Complete JSON content from Google Play Console > Setup > API access
- Create dedicated service account for Parent app or use existing one
```

### Notifications (Optional)
```
TEAMS_WEBHOOK
- Description: Microsoft Teams webhook URL (production only)
- Value: Get from Teams > Connectors > Incoming Webhook
```

## Required Keystore Files

### Directory Structure
```
keystores/
├── qa/
│   └── parent_qa_key.jks
├── staging/
│   └── parent_staging_key.jks
└── production/
    └── parent_production_key.jks
```

### Generate Keystores
```bash
# QA Keystore
keytool -genkey -v -keystore keystores/qa/parent_qa_key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias parent_qa_key \
  -storepass [QA_STORE_PASSWORD] \
  -keypass [QA_KEY_PASSWORD]

# Staging Keystore
keytool -genkey -v -keystore keystores/staging/parent_staging_key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias parent_staging_key \
  -storepass [STAGING_STORE_PASSWORD] \
  -keypass [STAGING_KEY_PASSWORD]

# Production Keystore (Use existing or generate new)
keytool -genkey -v -keystore keystores/production/parent_production_key.jks \
  -keyalg RSA -keysize 2048 -validity 25000 \
  -alias parent_production_key \
  -storepass [PRODUCTION_STORE_PASSWORD] \
  -keypass [PRODUCTION_KEY_PASSWORD]
```

## Firebase Setup

### 1. Create Parent App in Firebase
1. Go to Firebase Console
2. Select your project
3. Add Android app
4. Package name: `com.weego.parent`
5. Download `google-services.json`
6. Place in `parent/android/app/` directory

### 2. Enable App Distribution
1. Firebase Console > App Distribution
2. Add testers/groups:
   - `qa-testers`
   - `internal-team`
   - `parent-testers`


## Google Play Console Setup

### 1. Create Parent App
1. Google Play Console > Create app
2. App name: "Weego Parent"
3. Package name: `com.weego.parent`
4. Complete app details

### 2. Setup API Access
1. Google Cloud Console > Create service account
2. Download JSON key file
3. Google Play Console > Setup > API access
4. Link service account
5. Grant permissions:
   - View app information and download bulk reports
   - View and manage production releases
   - View and manage testing track releases

## Workflow Optimizations Implemented

### Build Speed Improvements
- ✅ Advanced caching for Flutter, Pub dependencies, and build artifacts
- ✅ Smart build preparation (skip heavy operations for non-production)
- ✅ Prioritize APK builds for QA (faster Firebase distribution)
- ✅ Skip tests and analysis by default (configurable)
- ✅ **Proper Makefile integration** - Uses existing `parent_cicd_build` command
- ✅ Optimized dependency bootstrapping with `--no-example`
- ✅ Environment variables for build optimization flags

### Firebase Distribution Optimization
- ✅ Simplified artifact handling (APK-first approach)
- ✅ Single deployment step instead of conditional branches
- ✅ Improved release notes formatting
- ✅ Faster build artifact management

### Cache Strategy
- ✅ Flutter SDK caching with version-specific keys
- ✅ Pub cache optimization
- ✅ Build artifact caching (environment-specific)
- ✅ Gradle dependency caching

## Manual Workflow Triggers

### Quick QA Build
```
Environment: qa
Build Type: apk
Skip Tests: true
Skip Analysis: true
```

### Production Build
```
Environment: production
Build Type: appbundle
Skip Tests: false
Skip Analysis: false
```

## Estimated Build Times

| Environment | Build Type | Est. Time | Notes |
|-------------|------------|-----------|-------|
| QA | APK (cached) | 3-5 min | Optimized for speed |
| QA | APK (clean) | 8-12 min | First build or cache miss |
| Production | App Bundle | 12-18 min | Full validation + signing |
| Staging | Both | 15-25 min | Complete builds |

## Troubleshooting

### Common Issues
1. **Keystore not found**: Ensure keystore files are in correct directory structure
2. **Firebase distribution fails**: Verify `FIREBASE_PARENT_APP_ID` and service account permissions
3. **Build cache issues**: Clear cache by changing cache key or running clean build
4. **Version conflicts**: Ensure version format is `major.minor.patch+buildNumber`

### Debug Commands
```bash
# Test Makefile commands locally
make parent_cicd_build ENV=qa BUILD_MODE=release BUILD_TYPE=apk VERSION_NAME=1.0.0 VERSION_CODE=1

# Manual Firebase distribution
firebase appdistribution:distribute parent/build/app/outputs/flutter-apk/app-qa-release.apk \
  --app 1:123456789:android:abcdef123456 \
  --groups "qa-testers,internal-team"

```