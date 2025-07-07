# 🎯 CI/CD Trigger Guide for Weego Flutter Apps

This comprehensive guide explains all the different ways you can trigger specific CI/CD pipelines for Driver, Parent, and Admin applications.

## 🚀 Available Trigger Methods

### 1. 🎛️ **Manual Workflow Dispatch** (Most Flexible)
### 2. 📝 **Commit Message Based Triggers** (Smart Detection)
### 3. 🏷️ **Label Based Triggers** (PR Labels)
### 4. 📁 **File Change Detection** (Automatic)
### 5. 🎯 **Selective Build Trigger** (Orchestrated)

---

## 1. 🎛️ Manual Workflow Dispatch

### How to Use:
1. Go to **GitHub Actions** tab
2. Select the workflow you want to run
3. Click **"Run workflow"** button
4. Configure options and run

### Available Workflows:
- **Driver App CI/CD** (`driver-app-cicd.yml`)
- **Parent App CI/CD** (`parent-app-cicd.yml`) 
- **Admin Web Deployment** (`admin-web-deployment.yml`)
- **Selective Build Trigger** (`selective-build-trigger.yml`)

### Manual Dispatch Options:

```yaml
Environment: develop | qa | staging | production
Build Type: apk | appbundle | both
Skip Tests: true | false
Force Deploy: true | false
Custom Version: "1.0.5+10" (optional)
Release Notes: "Custom release notes"
```

### Examples:
- **QA Testing**: Environment=`qa`, Build Type=`apk`, Skip Tests=`false`
- **Quick Build**: Environment=`develop`, Skip Tests=`true`
- **Production Release**: Environment=`production`, Build Type=`appbundle`

---

## 2. 📝 Commit Message Based Triggers

Trigger specific builds using keywords in commit messages.

### App-Specific Triggers:

| Trigger Keywords | Effect |
|------------------|--------|
| `[driver]` `📱:` `driver:` | Build Driver app only |
| `[parent]` `👨‍👩‍👧‍👦:` `parent:` | Build Parent app only |
| `[admin]` `🌐:` `admin:` | Build Admin web app only |

### Multi-App Triggers:

| Trigger Keywords | Effect |
|------------------|--------|
| `[all]` `🚀` `[build-all]` `build all` | Build all apps |
| `[mobile]` `📱👨‍👩‍👧‍👦` `mobile apps` | Build Driver + Parent |

### Build Options:

| Trigger Keywords | Effect |
|------------------|--------|
| `[skip-tests]` `[no-tests]` `skip test` | Skip test execution |
| `[force-deploy]` `[deploy]` | Force deployment |
| `[appbundle]` `[aab]` | Build App Bundle format |
| `[both]` `[apk-aab]` | Build both APK and AAB |

### Example Commit Messages:

```bash
# Build specific apps
git commit -m "feat: [driver] add new navigation feature"
git commit -m "fix: 📱 resolve login issue"
git commit -m "feat: [parent] add student tracking"

# Build multiple apps
git commit -m "feat: [mobile] update shared authentication"
git commit -m "refactor: [all] upgrade dependencies"

# With build options
git commit -m "hotfix: [driver] [skip-tests] critical bug fix"
git commit -m "feat: [parent] [appbundle] new feature for store"
git commit -m "release: [all] [force-deploy] v1.0.5 release"
```

---

## 3. 🏷️ Label Based Triggers (Pull Requests)

Add labels to PRs to trigger specific builds.

### App Selection Labels:

| Label | Description |
|-------|-------------|
| `build:driver` `🚗 driver` | Build Driver app |
| `build:parent` `👨‍👩‍👧‍👦 parent` | Build Parent app |
| `build:admin` `🌐 admin` | Build Admin web app |
| `build:mobile` `📱 mobile` | Build Driver + Parent |
| `build:all` `🚀 build-all` | Build all apps |

### Build Option Labels:

| Label | Description |
|-------|-------------|
| `build:appbundle` `📦 appbundle` | Build App Bundle |
| `build:both` `📦 both` | Build APK + AAB |
| `skip-tests` `🧪 skip-tests` | Skip tests |

### Priority Labels:

| Label | Description |
|-------|-------------|
| `priority:high` `🔥 urgent` | Trigger immediate build |

### How to Use:
1. Open your Pull Request
2. Add relevant labels from the sidebar
3. CI/CD will automatically trigger based on labels
4. Check PR comments for build status updates

### Label Suggestions:
The system automatically suggests available labels when you open a new PR.

---

## 4. 📁 File Change Detection (Automatic)

Builds automatically trigger based on changed files:

### Automatic Triggers:

| File Path Changes | Triggered Builds |
|-------------------|------------------|
| `driver/**` | Driver app |
| `parent/**` | Parent app |
| `admin/**` | Admin web app |
| `shared/**` `data/**` `domain/**` | Driver + Parent |
| `initializer/**` `resources/**` | Driver + Parent |

### Smart Detection:
- **Shared dependencies** → Triggers mobile apps (Driver + Parent)
- **App-specific changes** → Triggers only that app
- **Documentation changes** → No builds triggered

---

## 5. 🎯 Selective Build Trigger (Orchestrated)

Use the dedicated selective trigger workflow for maximum control.

### Workflow: `selective-build-trigger.yml`

### App Selection Options:
- **driver-only** → Build Driver app only
- **parent-only** → Build Parent app only  
- **admin-only** → Build Admin web app only
- **driver-and-parent** → Build both mobile apps
- **all-apps** → Build everything

### Advanced Features:
- **Custom versioning** → Override automatic version increment
- **Custom release notes** → Add specific deployment notes
- **Force deployment** → Deploy even without changes
- **Environment targeting** → Specific environment deployment

### Example Usage:
```yaml
Apps to Build: driver-and-parent
Environment: qa
Build Type: both
Skip Tests: false
Force Deploy: true
Custom Version: 1.2.0+15
Release Notes: "Testing new authentication flow"
```

---

## 🛠️ Branch-Based Environment Mapping

CI/CD automatically maps branches to environments:

| Branch | Environment | Deployment Target |
|--------|-------------|-------------------|
| `develop` | develop | Build only (debug) |
| `qa` | qa | Firebase App Distribution |
| `staging` | staging | Build only (release) |
| `main` | production | Google Play Store |

---

## 📊 Build Outputs & Artifacts

### Driver App Artifacts:
- **APK**: `driver-{environment}-{mode}-apk`
- **App Bundle**: `driver-{environment}-appbundle`

### Parent App Artifacts:
- **APK**: `parent-{environment}-{mode}-apk`
- **App Bundle**: `parent-{environment}-appbundle`

### Admin App Artifacts:
- **Web Build**: Deployed to S3 + CloudFront

---

## 🔄 Deployment Flow Examples

### 1. **Feature Development** (develop branch)
```bash
# Commit triggers build but no deployment
git commit -m "feat: [driver] add new feature"
git push origin develop
```
**Result**: Driver app builds in debug mode, no deployment

### 2. **QA Testing** (qa branch)
```bash
# Merge to qa triggers Firebase distribution
git checkout qa
git merge develop
git push origin qa
```
**Result**: Apps build in release mode → Firebase App Distribution

### 3. **Production Release** (main branch)
```bash
# Merge to main triggers Play Store deployment
git checkout main
git merge qa
git push origin main
```
**Result**: Apps build in release mode → Google Play Store

### 4. **Hotfix with Skip Tests**
```bash
git commit -m "hotfix: [driver] [skip-tests] critical security patch"
```
**Result**: Fast build without test execution

### 5. **Manual QA Build**
```
GitHub Actions → Driver App CI/CD → Run workflow
Environment: qa
Build Type: both
Force Deploy: true
```
**Result**: Manual trigger with both APK and AAB

---

## 🚨 Troubleshooting

### Common Issues:

1. **Build not triggered**
   - Check file paths match trigger patterns
   - Verify commit message keywords
   - Ensure labels are correctly applied

2. **Wrong environment**
   - Check branch name mapping
   - Use manual dispatch for specific environment

3. **Tests failing**
   - Use `[skip-tests]` for urgent fixes
   - Check test coverage requirements

4. **Deployment not happening**
   - Verify environment secrets are configured
   - Check branch protection rules
   - Use `force_deploy: true` for manual overrides

### Debug Steps:
1. Check **GitHub Actions** tab for detailed logs
2. Review **workflow run** summaries  
3. Check **Slack notifications** for status updates
4. Verify **artifact uploads** in completed runs

---

## 🎯 Best Practices

### Commit Messages:
- ✅ `feat: [driver] add GPS tracking`
- ✅ `fix: [mobile] resolve authentication bug`
- ✅ `hotfix: [all] [skip-tests] critical patch`
- ❌ `updated some files`
- ❌ `changes`

### PR Labels:
- Use **specific app labels** for focused testing
- Add **priority labels** for urgent changes
- Combine **build option labels** as needed

### Manual Dispatch:
- Use for **specific environment testing**
- Enable **force deploy** for emergency releases
- Set **custom versions** for release candidates

### Branch Strategy:
- **develop** → Feature development and testing
- **qa** → QA validation and Firebase testing
- **staging** → Pre-production validation  
- **main** → Production releases

---

**Happy Building!** 🚀

For questions or issues, check the troubleshooting section or contact the DevOps team.