#!/bin/bash
set -euo pipefail

# Print title
echo "========================================================================="
echo " Gradle Configuration Cache Invalidation Bug Demonstration"
echo "========================================================================="

# Create outside directory
mkdir -p ../outside

# Helper to write ../outside/local.properties
write_defines() {
  echo "flutter.dart-defines=$1" > ../outside/local.properties
}

# Ensure ../outside/local.properties exists before starting
write_defines "initial_value"

echo ""
echo "------------------------------------------------------------------------"
echo "Scenario A: Broken Implementation (Similar to PR #186352)"
echo "------------------------------------------------------------------------"
echo "1. Writing 'initial_value' to ../outside/local.properties..."
write_defines "initial_value"

echo "2. First Gradle Run (Initial configuration cache creation):"
./gradlew testBrokenCache --configuration-cache -q

echo "3. Updating ../outside/local.properties to 'changed_value'..."
write_defines "changed_value"

echo "4. Second Gradle Run (Checking configuration cache invalidation):"
./gradlew testBrokenCache --configuration-cache -q
echo "Observe that Gradle reused the configuration cache and printed the old 'initial_value'!"

echo ""
echo "------------------------------------------------------------------------"
echo "Scenario B: Correct Implementation (Using Gradle Providers API)"
echo "------------------------------------------------------------------------"
# Clean configuration cache for fresh start
echo "Cleaning configuration cache..."
rm -rf .gradle/configuration-cache

echo "1. Writing 'initial_value' to ../outside/local.properties..."
write_defines "initial_value"

echo "2. First Gradle Run (Initial configuration cache creation):"
./gradlew testCorrectCache --configuration-cache -q

echo "3. Updating ../outside/local.properties to 'changed_value'..."
write_defines "changed_value"

echo "4. Second Gradle Run (Checking configuration cache invalidation):"
./gradlew testCorrectCache --configuration-cache -q
echo "Observe that Gradle detected the change, forfeited the cache, re-read the file, and printed 'changed_value'!"
echo "========================================================================="
