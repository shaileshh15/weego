# CI/CD Setup Guide for Weego Flutter Apps

This document provides a comprehensive guide for setting up CI/CD workflows for the Driver and Parent Flutter applications.

## 🚀 Overview

The CI/CD setup includes:
- **Driver App**: Automated build, test, and deployment
- **Parent App**: Automated build, test, and deployment
- **Environment-wise deployment**: develop, qa, staging, production
- **Firebase App Distribution** for QA builds
- **Google Play Store** for production builds
- **Automatic version incrementing**
- **Modular reusable workflows**

## 🔧 Flutter Version Compatibility

### Current Setup
- **Flutter Version**: 3.32.0 (Latest stable)
- **Dart SDK**: 3.8.0 (included with Flutter 3.32.0)
- **Java Version**: 17 (LTS)
- **Melos Compatibility**: ✅ Compatible with melos ^6.3.3

### Version Requirements
The project uses melos ^6.3.3 which requires Dart SDK ^3.8.0. Flutter 3.32.0 includes Dart SDK 3.8.0, ensuring full compatibility.

### Important Notes
- **Melos Requirement**: melos >=6.3.3 <7.0.0-dev.1 requires SDK version ^3.8.0
- **Flutter Inclusion**: Flutter SDK includes the full Dart SDK, no separate installation needed
- **Latest Stable**: Flutter 3.32.0 is the latest stable release with Dart 3.8.0 support

## 📋 Required Secrets

### 🔐 General Secrets

Add these secrets in your GitHub repository settings (`Settings > Secrets and variables > Actions`):

```
# Slack Notifications
SLACK_WEBHOOK=https://hooks.slack.com/services/YOUR/SLACK/WEBHOOK

# Teams Notifications (Optional)
TEAMS_WEBHOOK=https://outlook.office.com/webhook/YOUR/TEAMS/WEBHOOK

# Firebase Service Account (JSON content as string)
FIREBASE_SERVICE_ACCOUNT_KEY={"type": "service_account", ...}

# Firebase App IDs
FIREBASE_DRIVER_APP_ID=1:123456789:android:abcdef123456
FIREBASE_PARENT_APP_ID=1:123456789:android:fedcba654321
```

### 🤖 Driver App Android Signing Secrets

```
# Development Environment
ANDROID_STORE_PASSWORD_DEVELOP=your_dev_keystore_password
ANDROID_KEY_ALIAS_DEVELOP=your_dev_key_alias
ANDROID_KEY_PASSWORD_DEVELOP=your_dev_key_password

# QA Environment
ANDROID_STORE_PASSWORD_QA=your_qa_keystore_password
ANDROID_KEY_ALIAS_QA=your_qa_key_alias
ANDROID_KEY_PASSWORD_QA=your_qa_key_password

# Staging Environment
ANDROID_STORE_PASSWORD_STAGING=your_staging_keystore_password
ANDROID_KEY_ALIAS_STAGING=your_staging_key_alias
ANDROID_KEY_PASSWORD_STAGING=your_staging_key_password

# Production Environment
ANDROID_STORE_PASSWORD_PRODUCTION=your_prod_keystore_password
ANDROID_KEY_ALIAS_PRODUCTION=your_prod_key_alias
ANDROID_KEY_PASSWORD_PRODUCTION=your_prod_key_password
```

### 👨‍👩‍👧‍👦 Parent App Android Signing Secrets

```
# Development Environment
ANDROID_PARENT_STORE_PASSWORD_DEVELOP=your_parent_dev_keystore_password
ANDROID_PARENT_KEY_ALIAS_DEVELOP=your_parent_dev_key_alias
ANDROID_PARENT_KEY_PASSWORD_DEVELOP=your_parent_dev_key_password

# QA Environment
ANDROID_PARENT_STORE_PASSWORD_QA=your_parent_qa_keystore_password
ANDROID_PARENT_KEY_ALIAS_QA=your_parent_qa_key_alias
ANDROID_PARENT_KEY_PASSWORD_QA=your_parent_qa_key_password

# Staging Environment
ANDROID_PARENT_STORE_PASSWORD_STAGING=your_parent_staging_keystore_password
ANDROID_PARENT_KEY_ALIAS_STAGING=your_parent_staging_key_alias
ANDROID_PARENT_KEY_PASSWORD_STAGING=your_parent_staging_key_password

# Production Environment
ANDROID_PARENT_STORE_PASSWORD_PRODUCTION=your_parent_prod_keystore_password
ANDROID_PARENT_KEY_ALIAS_PRODUCTION=your_parent_prod_key_alias
ANDROID_PARENT_KEY_PASSWORD_PRODUCTION=your_parent_prod_key_password
```

### 🏪 Google Play Store Secrets

```
# Driver App
GOOGLE_PLAY_SERVICE_ACCOUNT={"type": "service_account", ...}

# Parent App
GOOGLE_PLAY_PARENT_SERVICE_ACCOUNT={"type": "service_account", ...}
```

## 🗂️ File Structure Requirements

Ensure your keystore files are organized as follows:

```
driver/
├── keystores/
│   ├── develop/
│   │   └── driver_develop_key.jks
│   ├── qa/
│   │   └── driver_qa_key.jks
│   ├── staging/
│   │   └── driver_staging_key.jks
│   └── production/
│       └── driver_production_key.jks

parent/
├── keystores/
│   ├── develop/
│   │   └── parent_develop_key.jks
│   ├── qa/
│   │   └── parent_qa_key.jks
│   ├── staging/
│   │   └── parent_staging_key.jks
│   └── production/
│       └── parent_production_key.jks
```

## 🔄 Workflow Triggers

### Driver App (`driver-app-cicd.yml`)

**Triggers on:**
- Push to: `develop`, `qa`, `staging`, `main`
- PR to: `develop`, `qa`, `staging`, `main`
- Manual dispatch with environment selection
- Changes in: `driver/**`, `shared/**`, `data/**`, `domain/**`, `initializer/**`, `resources/**`

### Parent App (`parent-app-cicd.yml`)

**Triggers on:**
- Push to: `develop`, `qa`, `staging`, `main`
- PR to: `develop`, `qa`, `staging`, `main`
- Manual dispatch with environment selection
- Changes in: `parent/**`, `shared/**`, `data/**`, `domain/**`, `initializer/**`, `resources/**`

## 🔄 Version Management

Versions are automatically incremented:
- **Version Name**: Remains same (e.g., `1.0.5`)
- **Version Code**: Incremented for each build (e.g., `10` → `11`)
- **Format**: `1.0.5+11`

## 🎯 Deployment Strategy

### Environment Mapping

| Branch | Environment | Build Mode | Deployment Target |
|--------|-------------|------------|-------------------|
| `develop` | develop | debug | None (build only) |
| `qa` | qa | release | Firebase App Distribution |
| `staging` | staging | release | None (build only) |
| `main` | production | release | Google Play Store |

### Firebase App Distribution

**QA Environment only:**
- Automatic deployment on `qa` branch pushes
- Distributed to groups: `qa-testers`, `internal-team`
- For Parent app: additional `parent-testers` group

### Google Play Store

**Production Environment only:**
- Automatic deployment on `main` branch pushes
- Deployed to `internal` track
- Requires manual promotion to other tracks

## 🔧 Firebase Setup

### 1. Create Firebase Project
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Create Firebase project
firebase projects:create weego-mobile-distribution
```

### 2. Enable App Distribution
1. Go to Firebase Console → Project Settings
2. Navigate to App Distribution
3. Add your Android apps
4. Get App IDs and add to secrets

### 3. Create Service Account
1. Go to Google Cloud Console
2. Navigate to IAM & Admin → Service Accounts
3. Create service account with Firebase App Distribution Admin role
4. Download JSON key and add to `FIREBASE_SERVICE_ACCOUNT_KEY` secret

### 4. Create Tester Groups
```bash
# Create tester groups
firebase appdistribution:group:create qa-testers
firebase appdistribution:group:create internal-team
firebase appdistribution:group:create parent-testers

# Add testers to groups
firebase appdistribution:testers:add test1@example.com test2@example.com --group qa-testers
```

## 🎮 Google Play Store Setup

### 1. Create Google Play Console Account
1. Sign up for Google Play Console
2. Create Developer Account ($25 fee)

### 2. Create Apps
1. Create "Driver" app with package `com.weego.driver`
2. Create "Parent" app with package `com.weego.parent`

### 3. API Access Setup
1. Go to Google Cloud Console
2. Enable Google Play Android Developer API
3. Create service account with Google Play Developer role
4. Download JSON and add to secrets

### 4. Upload Initial Release
1. Build signed AAB manually
2. Upload to Play Console internal track
3. Fill required store listing information

## 🚨 Notifications Setup

### Slack Integration
1. Create Slack App or use incoming webhooks
2. Create `#mobile-deployments` channel
3. Add webhook URL to `SLACK_WEBHOOK` secret

### Teams Integration (Optional)
1. Create Teams channel
2. Add Incoming Webhook connector
3. Add webhook URL to `TEAMS_WEBHOOK` secret

## 🔍 Monitoring & Debugging

### Build Status
- Check GitHub Actions tab for build status
- Review logs for any failures
- Check Slack/Teams for notifications

### Firebase Distribution
- Check Firebase Console → App Distribution
- Verify testers receive notifications
- Monitor download metrics

### Play Store
- Check Google Play Console for upload status
- Review release management section
- Monitor crash reports and ANRs

## 🎯 Usage Examples

### Manual Workflow Dispatch
1. Go to GitHub Actions tab
2. Select "Driver App CI/CD" or "Parent App CI/CD"
3. Click "Run workflow"
4. Select environment and build type
5. Click "Run workflow"

### Version Updates
Versions are automatically managed, but for manual updates:
```bash
# Update version in pubspec.yaml
version: 1.0.6+12

# Commit and push
git add pubspec.yaml
git commit -m "chore: bump version to 1.0.6+12"
git push
```

## 🛠️ Troubleshooting

### Common Issues

1. **Keystore not found**
   - Verify keystore files are in correct paths
   - Check keystore secrets are set correctly

2. **Firebase distribution fails**
   - Verify `FIREBASE_SERVICE_ACCOUNT_KEY` is valid JSON
   - Check App IDs are correct
   - Ensure tester groups exist

3. **Play Store upload fails**
   - Verify service account has proper permissions
   - Check package names match
   - Ensure version codes are incremental

4. **Build failures**
   - Check Flutter and dependencies versions
   - Verify Android SDK setup
   - Review build logs for specific errors

### Getting Help

1. Check GitHub Actions logs
2. Review Firebase Console logs
3. Check Google Play Console for detailed errors
4. Contact team in Slack `#mobile-deployments`

## 📚 Additional Resources

- [Firebase App Distribution Docs](https://firebase.google.com/docs/app-distribution)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer)
- [Flutter CI/CD Best Practices](https://docs.flutter.dev/deployment/cd)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)

---

**Last Updated**: $(date)
**Version**: 1.0.0