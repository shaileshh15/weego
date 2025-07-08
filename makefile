ifeq ($(OS),Windows_NT)
    BUILD_CMD=.\build_and_run_app.bat
    METRICS_CMD=.\tools\dart_code_metrics.bat
    COMMIT_CHECK_CMD=.\tools\check_commit_message.bat
else
    BUILD_CMD=./build_and_run_app.sh
    METRICS_CMD=./tools/dart_code_metrics.sh
    COMMIT_CHECK_CMD=./tools/check_commit_message.sh
endif

update_app_icon:
	cd app && flutter pub run flutter_launcher_icons:main -f app_icon/app-icon.yaml

update_splash:
	cd app && flutter pub run flutter_native_splash:create --path=splash/splash.yaml

remove_splash:
	cd trackflutter-dynamic-form-sdk-app && flutter pub run flutter_native_splash:remove --path=splash/splash.yaml

l10n:
	@melos run l10n

test:
	@melos run test

test_app:
	@melos run test_app

test_domain:
	@melos run test_domain

test_data:
	@melos run test_data

test_shared:
	@melos run test_shared

clean:
	@melos clean

pub_get:
	@melos bootstrap

format:
	@melos run format

analyze:
	@melos run analyze

analyze_app:
	@melos run analyze_app

analyze_data:
	@melos run analyze_data

analyze_domain:
	@melos run analyze_domain

analyze_shared:
	@melos run analyze_shared

lint:
	@melos run lint

metrics:
	@melos run metrics

metrics_app:
	@melos run metrics_app

metrics_data:
	@melos run metrics_data

metrics_domain:
	@melos run metrics_domain

metrics_shared:
	@melos run metrics_shared

format_lint:
	@melos run format_lint

test_coverage:
	@melos run test_coverage

check_unused_files:
	@melos run check_unused_files

sync:
	@melos bootstrap
	@melos run l10n
	@melos run force_build_all

build_all:
	@melos run build_all
build_app:
	@melos run build_app
build_domain:
	@melos run build_domain
build_data:
	@melos run build_data
build_shared:
	@melos run build_shared
build_flutter_dynamic_form_sdk:
	@melos run build_flutter_dynamic_form_sdk
force_build_all:
	@melos run force_build_all
force_build_app:
	@melos run force_build_app
force_build_domain:
	@melos run force_build_domain
force_build_data:
	@melos run force_build_data
force_build_shared:
	@melos run force_build_shared
force_build_flutter_dynamic_form_sdk:
	@melos run force_build_flutter_dynamic_form_sdk
watch_all:
	@melos run watch_all
watch_app:
	@melos run watch_app
watch_domain:
	@melos run watch_domain
watch_data:
	@melos run watch_data
watch_shared:
	@melos run watch_shared
force_watch_all:
	@melos run force_watch_all
force_watch_app:
	@melos run force_watch_app
force_watch_domain:
	@melos run force_watch_domain
force_watch_data:
	@melos run force_watch_data
force_watch_shared:
	@melos run force_watch_shared

run_dev:
	cd tools && $(BUILD_CMD) develop run

run_qa:
	cd tools && $(BUILD_CMD) qa run

run_stg:
	cd tools && $(BUILD_CMD) staging run
	
run_prod:
	cd tools && $(BUILD_CMD) production run

build_dev_apk:
	cd tools && $(BUILD_CMD) develop build apk

build_qa_apk:
	cd tools && $(BUILD_CMD) qa build apk

build_stg_apk:
	cd tools && $(BUILD_CMD) staging build apk

build_prod_apk:
	cd tools && $(BUILD_CMD) production build apk

build_dev_bundle:
	cd tools && $(BUILD_CMD) develop build appbundle

build_qa_bundle:
	cd tools && chmod +x $(BUILD_CMD) && ls -l && pwd && $(BUILD_CMD) qa build appbundle

build_stg_bundle:
	cd tools && $(BUILD_CMD) staging build appbundle

build_prod_bundle:
	cd tools && $(BUILD_CMD) production build appbundle

build_dev_ios:
	cd tools && $(BUILD_CMD) develop build ios

build_qa_ios:
	cd tools && $(BUILD_CMD) qa build ios

build_stg_ios:
	cd tools && $(BUILD_CMD) staging build ios

build_prod_ios:
	cd tools && $(BUILD_CMD) production build ios

build_dev_ipa:
	cd tools && $(BUILD_CMD) develop build ipa --export-options-plist=ios/config/develop/exportOptions.plist

build_qa_ipa:
	cd tools && $(BUILD_CMD) qa build ipa --export-options-plist=ios/config/qa/exportOptions.plist

build_stg_ipa:
	cd tools && $(BUILD_CMD) staging build ipa --export-options-plist=ios/config/staging/exportOptions.plist

build_prod_ipa:
	cd tools && $(BUILD_CMD) production build ipa --export-options-plist=ios/config/production/exportOptions.plist

pub_get_data:
	@melos run pub_get_data
pub_get_domain:
	@melos run pub_get_domain
pub_get_app:
	@melos run pub_get_app
pub_get_shared:
	@melos run pub_get_shared

dart_code_metrics:
	$(METRICS_CMD)

check_commit_message:
	$(COMMIT_CHECK_CMD) "$(shell git log --format=%B -n 1 --no-merges $(BITBUCKET_COMMIT))"

gen_env:
	dart pub get --directory=tools/gen_env
	dart run tools/gen_env/lib/main.dart

pub_upgrade:
	melos pub_upgrade
	
pub_sync:
	./tools/sync_all_pub_versions.sh
	melos bootstrap

dart_fix:
	dart fix --apply

# =============================================================================
# DRIVER APP QA BUNDLE - Complete Build Commands
# =============================================================================

# Step 1: Clean and prepare environment
driver_qa_clean:
	@echo "🧹 Cleaning driver app for QA build..."
	@melos clean
	@melos bootstrap
	@echo "✅ Environment cleaned and dependencies bootstrapped"

# Step 2: Force build all modules
driver_qa_build_modules:
	@echo "🔨 Force building all modules..."
	@melos run force_build_all
	@echo "✅ All modules built successfully"

# Step 3: Generate localization
driver_qa_l10n:
	@echo "🌍 Generating localization files..."
	@melos run l10n
	@echo "✅ Localization files generated"

# Step 4: Run tests (optional)
driver_qa_test:
	@echo "🧪 Running driver app tests..."
	@cd driver && flutter test
	@echo "✅ Tests completed successfully"

# Step 5: Analyze code (optional)
driver_qa_analyze:
	@echo "🔍 Analyzing driver app code..."
	@cd driver && flutter analyze --fatal-infos
	@echo "✅ Code analysis completed"

# Step 6: Build QA App Bundle
driver_qa_bundle:
	@echo "📦 Building driver app bundle for QA environment..."
	@cd driver && flutter build appbundle \
		--release \
		--flavor qa \
		--dart-define=FLAVOR=qa \
		--dart-define=ENV=qa \
		--obfuscate \
		--split-debug-info=build/app/outputs/symbols
	@echo "✅ QA App Bundle built successfully"
	@echo "📁 Bundle location: driver/build/app/outputs/bundle/qaRelease/"

# Step 7: Complete QA bundle build (all steps)
driver_qa_bundle_complete:
	@echo "🚀 Starting complete driver QA bundle build..."
	@$(MAKE) driver_qa_clean
	@$(MAKE) driver_qa_build_modules
	@$(MAKE) driver_qa_l10n
	@$(MAKE) driver_qa_bundle
	@echo "🎉 Driver QA bundle build completed successfully!"
	@echo "📁 Find your bundle at: driver/build/app/outputs/bundle/qaRelease/app-qa-release.aab"

# Step 8: Complete QA bundle with tests
driver_qa_bundle_with_tests:
	@echo "🚀 Starting complete driver QA bundle build with tests..."
	@$(MAKE) driver_qa_clean
	@$(MAKE) driver_qa_build_modules
	@$(MAKE) driver_qa_l10n
	@$(MAKE) driver_qa_test
	@$(MAKE) driver_qa_analyze
	@$(MAKE) driver_qa_bundle
	@echo "🎉 Driver QA bundle with tests completed successfully!"

# Step 9: Quick QA bundle (skip tests and analysis)
driver_qa_bundle_quick:
	@echo "⚡ Quick driver QA bundle build..."
	@melos run force_build_all
	@melos run l10n
	@cd driver && flutter build appbundle --release --flavor qa --dart-define=FLAVOR=qa
	@echo "⚡ Quick QA bundle completed!"

# =============================================================================
# PARENT APP QA BUNDLE - Complete Build Commands
# =============================================================================

# Step 1: Clean and prepare environment
parent_qa_clean:
	@echo "🧹 Cleaning parent app for QA build..."
	@melos clean
	@melos bootstrap
	@echo "✅ Environment cleaned and dependencies bootstrapped"

# Step 2: Force build all modules
parent_qa_build_modules:
	@echo "🔨 Force building all modules..."
	@melos run force_build_all
	@echo "✅ All modules built successfully"

# Step 3: Generate localization
parent_qa_l10n:
	@echo "🌍 Generating localization files..."
	@melos run l10n
	@echo "✅ Localization files generated"

# Step 4: Run tests (optional)
parent_qa_test:
	@echo "🧪 Running parent app tests..."
	@cd parent && flutter test
	@echo "✅ Tests completed successfully"

# Step 5: Analyze code (optional)
parent_qa_analyze:
	@echo "🔍 Analyzing parent app code..."
	@cd parent && flutter analyze --fatal-infos
	@echo "✅ Code analysis completed"

# Step 6: Build QA App Bundle
parent_qa_bundle:
	@echo "📦 Building parent app bundle for QA environment..."
	@cd parent && flutter build appbundle \
		--release \
		--flavor qa \
		--dart-define=FLAVOR=qa \
		--dart-define=ENV=qa \
		--obfuscate \
		--split-debug-info=build/app/outputs/symbols
	@echo "✅ QA App Bundle built successfully"
	@echo "📁 Bundle location: parent/build/app/outputs/bundle/qaRelease/"

# Step 7: Complete QA bundle build (all steps)
parent_qa_bundle_complete:
	@echo "🚀 Starting complete parent QA bundle build..."
	@$(MAKE) parent_qa_clean
	@$(MAKE) parent_qa_build_modules
	@$(MAKE) parent_qa_l10n
	@$(MAKE) parent_qa_bundle
	@echo "🎉 Parent QA bundle build completed successfully!"
	@echo "📁 Find your bundle at: parent/build/app/outputs/bundle/qaRelease/app-qa-release.aab"

# Step 8: Complete QA bundle with tests
parent_qa_bundle_with_tests:
	@echo "🚀 Starting complete parent QA bundle build with tests..."
	@$(MAKE) parent_qa_clean
	@$(MAKE) parent_qa_build_modules
	@$(MAKE) parent_qa_l10n
	@$(MAKE) parent_qa_test
	@$(MAKE) parent_qa_analyze
	@$(MAKE) parent_qa_bundle
	@echo "🎉 Parent QA bundle with tests completed successfully!"

# Step 9: Quick QA bundle (skip tests and analysis)
parent_qa_bundle_quick:
	@echo "⚡ Quick parent QA bundle build..."
	@melos run force_build_all
	@melos run l10n
	@cd parent && flutter build appbundle --release --flavor qa --dart-define=FLAVOR=qa
	@echo "⚡ Quick QA bundle completed!"

# =============================================================================
# PARENT APP UTILITY COMMANDS
# =============================================================================

# Check QA bundle info
parent_qa_bundle_info:
	@echo "📊 Parent QA Bundle Information:"
	@cd parent && find build/app/outputs/bundle/qaRelease/ -name "*.aab" -exec ls -lh {} \;
	@cd parent && find build/app/outputs/bundle/qaRelease/ -name "*.aab" -exec file {} \;

# Clean only QA build artifacts
parent_qa_clean_build:
	@echo "🧹 Cleaning parent QA build artifacts..."
	@cd parent && rm -rf build/app/outputs/bundle/qaRelease/
	@cd parent && rm -rf build/app/outputs/symbols/
	@echo "✅ Parent QA build artifacts cleaned"

# Verify QA environment setup
parent_qa_verify:
	@echo "🔍 Verifying parent QA environment setup..."
	@cd parent && flutter doctor
	@cd parent && flutter pub deps
	@echo "📋 Current directory: $(shell pwd)"
	@echo "📋 Flutter version: $(shell cd parent && flutter --version | head -n 1)"
	@echo "✅ Parent environment verification completed"

# =============================================================================
# UTILITY COMMANDS FOR QA BUILDS
# =============================================================================

# Check QA bundle info
driver_qa_bundle_info:
	@echo "📊 Driver QA Bundle Information:"
	@cd driver && find build/app/outputs/bundle/qaRelease/ -name "*.aab" -exec ls -lh {} \;
	@cd driver && find build/app/outputs/bundle/qaRelease/ -name "*.aab" -exec file {} \;

# Clean only QA build artifacts
driver_qa_clean_build:
	@echo "🧹 Cleaning QA build artifacts..."
	@cd driver && rm -rf build/app/outputs/bundle/qaRelease/
	@cd driver && rm -rf build/app/outputs/symbols/
	@echo "✅ QA build artifacts cleaned"

# Verify QA environment setup
driver_qa_verify:
	@echo "🔍 Verifying QA environment setup..."
	@cd driver && flutter doctor
	@cd driver && flutter pub deps
	@echo "📋 Current directory: $(shell pwd)"
	@echo "📋 Flutter version: $(shell cd driver && flutter --version | head -n 1)"
	@echo "✅ Environment verification completed"

# =============================================================================
# HELP COMMAND
# =============================================================================

help_qa_build:
	@echo "🚀 QA Bundle Build Commands:"
	@echo ""
	@echo "============= DRIVER APP ============="
	@echo "Main Commands:"
	@echo "  make driver_qa_bundle_complete    - Complete QA bundle build (recommended)"
	@echo "  make driver_qa_bundle_with_tests  - Complete build with tests and analysis"
	@echo "  make driver_qa_bundle_quick       - Quick build (skip tests)"
	@echo ""
	@echo "Individual Steps:"
	@echo "  make driver_qa_clean              - Clean environment"
	@echo "  make driver_qa_build_modules      - Build all modules"
	@echo "  make driver_qa_l10n               - Generate localization"
	@echo "  make driver_qa_test               - Run tests"
	@echo "  make driver_qa_analyze            - Analyze code"
	@echo "  make driver_qa_bundle             - Build bundle only"
	@echo ""
	@echo "Utilities:"
	@echo "  make driver_qa_bundle_info        - Show bundle information"
	@echo "  make driver_qa_clean_build        - Clean build artifacts"
	@echo "  make driver_qa_verify             - Verify environment"
	@echo ""
	@echo "============= PARENT APP ============="
	@echo "Main Commands:"
	@echo "  make parent_qa_bundle_complete    - Complete QA bundle build (recommended)"
	@echo "  make parent_qa_bundle_with_tests  - Complete build with tests and analysis"
	@echo "  make parent_qa_bundle_quick       - Quick build (skip tests)"
	@echo ""
	@echo "Individual Steps:"
	@echo "  make parent_qa_clean              - Clean environment"
	@echo "  make parent_qa_build_modules      - Build all modules"
	@echo "  make parent_qa_l10n               - Generate localization"
	@echo "  make parent_qa_test               - Run tests"
	@echo "  make parent_qa_analyze            - Analyze code"
	@echo "  make parent_qa_bundle             - Build bundle only"
	@echo ""
	@echo "Utilities:"
	@echo "  make parent_qa_bundle_info        - Show bundle information"
	@echo "  make parent_qa_clean_build        - Clean build artifacts"
	@echo "  make parent_qa_verify             - Verify environment"
	@echo ""
	@echo "🎯 Quick Start:"
	@echo "  make driver_qa_bundle_complete"
	@echo "  make parent_qa_bundle_complete"

# =============================================================================
# DYNAMIC BUILD COMMANDS FOR CI/CD INTEGRATION
# =============================================================================

# Driver APK build with dynamic parameters
driver_build_apk:
	@echo "📱 Building Driver APK..."
	@echo "Environment: $(ENV)"
	@echo "Build Mode: $(BUILD_MODE)"
	@echo "Version: $(VERSION_NAME)+$(VERSION_CODE)"
	@cd driver && flutter build apk \
		--$(BUILD_MODE) \
		--flavor $(ENV) \
		--dart-define=FLAVOR=$(ENV) \
		--dart-define=ENV=$(ENV) \
		--dart-define=BUILD_NUMBER=$(VERSION_CODE) \
		--build-name=$(VERSION_NAME) \
		--build-number=$(VERSION_CODE) \
		--obfuscate \
		--split-debug-info=build/app/outputs/symbols
	@echo "✅ Driver APK built successfully!"

# Driver App Bundle build with dynamic parameters
driver_build_appbundle:
	@echo "📦 Building Driver App Bundle..."
	@echo "Environment: $(ENV)"
	@echo "Build Mode: $(BUILD_MODE)"
	@echo "Version: $(VERSION_NAME)+$(VERSION_CODE)"
	@cd driver && flutter build appbundle \
		--$(BUILD_MODE) \
		--flavor $(ENV) \
		--dart-define=FLAVOR=$(ENV) \
		--dart-define=ENV=$(ENV) \
		--dart-define=BUILD_NUMBER=$(VERSION_CODE) \
		--build-name=$(VERSION_NAME) \
		--build-number=$(VERSION_CODE) \
		--obfuscate \
		--split-debug-info=build/app/outputs/symbols
	@echo "✅ Driver App Bundle built successfully!"

# Parent APK build with dynamic parameters
parent_build_apk:
	@echo "📱 Building Parent APK..."
	@echo "Environment: $(ENV)"
	@echo "Build Mode: $(BUILD_MODE)"
	@echo "Version: $(VERSION_NAME)+$(VERSION_CODE)"
#	@chmod +x parent/android/gradlew
	@cd parent && flutter build apk \
		--$(BUILD_MODE) \
		--flavor $(ENV) \
		--dart-define=FLAVOR=$(ENV) \
		--dart-define=ENV=$(ENV) \
		--dart-define=BUILD_NUMBER=$(VERSION_CODE) \
		--build-name=$(VERSION_NAME) \
		--build-number=$(VERSION_CODE) \
		--obfuscate \
		--split-debug-info=build/app/outputs/symbols
	@echo "✅ Parent APK built successfully!"

# Parent App Bundle build with dynamic parameters
parent_build_appbundle:
	@echo "📦 Building Parent App Bundle..."
	@echo "Environment: $(ENV)"
	@echo "Build Mode: $(BUILD_MODE)"
	@echo "Version: $(VERSION_NAME)+$(VERSION_CODE)"
#	@chmod +x parent/android/gradlew
	@cd parent && flutter build appbundle \
		--$(BUILD_MODE) \
		--flavor $(ENV) \
		--dart-define=FLAVOR=$(ENV) \
		--dart-define=ENV=$(ENV) \
		--dart-define=BUILD_NUMBER=$(VERSION_CODE) \
		--build-name=$(VERSION_NAME) \
		--build-number=$(VERSION_CODE) \
		--obfuscate \
		--split-debug-info=build/app/outputs/symbols
	@echo "✅ Parent App Bundle built successfully!"

# =============================================================================
# CI/CD HELPER COMMANDS WITH PARAMETER VALIDATION
# =============================================================================

# Validate required parameters
validate_build_params:
	@echo "🔍 Validating build parameters..."
	@if [ -z "$(ENV)" ]; then echo "❌ ENV parameter is required"; exit 1; fi
	@if [ -z "$(BUILD_MODE)" ]; then echo "❌ BUILD_MODE parameter is required"; exit 1; fi
	@if [ -z "$(VERSION_NAME)" ]; then echo "❌ VERSION_NAME parameter is required"; exit 1; fi
	@if [ -z "$(VERSION_CODE)" ]; then echo "❌ VERSION_CODE parameter is required"; exit 1; fi
	@echo "✅ All build parameters validated successfully"
	@echo "  ENV: $(ENV)"
	@echo "  BUILD_MODE: $(BUILD_MODE)"
	@echo "  VERSION: $(VERSION_NAME)+$(VERSION_CODE)"

# Complete driver build with parameter validation
driver_cicd_build:
	@$(MAKE) validate_build_params
	@$(MAKE) driver_qa_build_modules
	@$(MAKE) driver_qa_l10n
	@if [ "$(BUILD_TYPE)" = "appbundle" ] || [ "$(BUILD_TYPE)" = "both" ]; then \
		$(MAKE) driver_build_appbundle; \
	fi
	@if [ "$(BUILD_TYPE)" = "apk" ] || [ "$(BUILD_TYPE)" = "both" ]; then \
		$(MAKE) driver_build_apk; \
	fi
	@echo "🎉 Driver CI/CD build completed!"

# Complete parent build with parameter validation
parent_cicd_build:
	@$(MAKE) validate_build_params
	@$(MAKE) parent_qa_build_modules
	@$(MAKE) parent_qa_l10n
	@if [ "$(BUILD_TYPE)" = "appbundle" ] || [ "$(BUILD_TYPE)" = "both" ]; then \
		$(MAKE) parent_build_appbundle; \
	fi
	@if [ "$(BUILD_TYPE)" = "apk" ] || [ "$(BUILD_TYPE)" = "both" ]; then \
		$(MAKE) parent_build_apk; \
	fi
	@echo "🎉 Parent CI/CD build completed!"

# =============================================================================
# CONVENIENCE COMMANDS FOR TESTING MAKEFILE LOCALLY
# =============================================================================

# Test driver build locally with sample parameters
test_driver_local:
	@$(MAKE) driver_cicd_build \
		ENV=qa \
		BUILD_MODE=release \
		BUILD_TYPE=appbundle \
		VERSION_NAME=1.0.0 \
		VERSION_CODE=1

# Test parent build locally with sample parameters
test_parent_local:
	@$(MAKE) parent_cicd_build \
		ENV=qa \
		BUILD_MODE=release \
		BUILD_TYPE=appbundle \
		VERSION_NAME=1.0.0 \
		VERSION_CODE=1

# =============================================================================
# UPDATED HELP COMMAND
# =============================================================================

help_cicd_build:
	@echo "🚀 CI/CD Makefile Commands:"
	@echo ""
	@echo "============= MAIN CI/CD COMMANDS ============="
	@echo "  make driver_cicd_build ENV=qa BUILD_MODE=release BUILD_TYPE=appbundle VERSION_NAME=1.0.0 VERSION_CODE=1"
	@echo "  make parent_cicd_build ENV=qa BUILD_MODE=release BUILD_TYPE=appbundle VERSION_NAME=1.0.0 VERSION_CODE=1"
	@echo ""
	@echo "============= INDIVIDUAL BUILD COMMANDS ============="
	@echo "  make driver_build_apk ENV=qa BUILD_MODE=release VERSION_NAME=1.0.0 VERSION_CODE=1"
	@echo "  make driver_build_appbundle ENV=qa BUILD_MODE=release VERSION_NAME=1.0.0 VERSION_CODE=1"
	@echo "  make parent_build_apk ENV=qa BUILD_MODE=release VERSION_NAME=1.0.0 VERSION_CODE=1"
	@echo "  make parent_build_appbundle ENV=qa BUILD_MODE=release VERSION_NAME=1.0.0 VERSION_CODE=1"
	@echo ""
	@echo "============= REQUIRED PARAMETERS ============="
	@echo "  ENV         - Environment (develop, qa, staging, production)"
	@echo "  BUILD_MODE  - Build mode (debug, release)"
	@echo "  BUILD_TYPE  - Build type (apk, appbundle, both)"
	@echo "  VERSION_NAME - Version name (e.g., 1.0.0)"
	@echo "  VERSION_CODE - Version code (e.g., 1)"
	@echo ""
	@echo "============= TESTING COMMANDS ============="
	@echo "  make test_driver_local  - Test driver build with sample parameters"
	@echo "  make test_parent_local  - Test parent build with sample parameters"
	@echo ""
	@echo "🎯 Example CI/CD Usage:"
	@echo "  make driver_cicd_build ENV=qa BUILD_MODE=release BUILD_TYPE=both VERSION_NAME=1.2.3 VERSION_CODE=123"
