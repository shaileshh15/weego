#!/bin/bash

# Get the app name from the argument
APP_NAME=$1
MELOS_ROOT_PATH=${MELOS_ROOT_PATH:-$(pwd)}

# Run the Dart script directly to ensure proper stdin handling
cd "$MELOS_ROOT_PATH" && dart tools/update_version.dart $APP_NAME