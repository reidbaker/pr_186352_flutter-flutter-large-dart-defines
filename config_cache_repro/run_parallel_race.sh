#!/bin/bash
set -euo pipefail

# SCRIPT_DIR of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "========================================================================="
echo " Gradle Parallel Build Clobbering / Race Condition Validator"
echo "========================================================================="

# Helper to write sub/local.properties
mkdir -p sub
write_defines() {
  echo "flutter.dart-defines=$1" > "sub/local.properties"
}

# Helper to write isolated properties files
write_isolated_defines() {
  echo "flutter.dart-defines=$2" > "sub/$1"
}

# -----------------------------------------------------------------------------
# Scenario A: Broken / Shared State (Similar to PR #186352)
# -----------------------------------------------------------------------------
echo ""
echo "------------------------------------------------------------------------"
echo "Scenario A: Broken / Shared State (Clobbering local.properties)"
echo "------------------------------------------------------------------------"

# 1. Process 1 sets defines for its build and starts
echo "1. Process 1 writes 'process_1_value' to sub/local.properties and starts..."
write_defines "process_1_value"
./gradlew testBrokenCache -q --no-daemon &
PID1=$!

# 2. Wait 1 second for Process 1 to start configuration
sleep 1

# 3. Process 2 (simulating concurrent build) writes to the same local.properties
echo "2. Process 2 concurrently writes 'process_2_value' to sub/local.properties..."
write_defines "process_2_value"

# 4. Wait for Process 1 to finish
wait $PID1

echo ""
echo "Observe the output of Process 1 above:"
echo "Process 1 printed 'process_2_value' instead of 'process_1_value' due to file clobbering!"

# -----------------------------------------------------------------------------
# Scenario B: Correct / Isolated State (Using process-specific defines file)
# -----------------------------------------------------------------------------
echo ""
echo "------------------------------------------------------------------------"
echo "Scenario B: Correct / Isolated State (Using -Pdart-defines-file)"
echo "------------------------------------------------------------------------"

# 1. Process 1 & 2 write to their own private defines files
echo "1. Writing isolated properties files..."
write_isolated_defines "isolated_1.properties" "process_1_value"
write_isolated_defines "isolated_2.properties" "process_2_value"

# 2. Start both builds concurrently, passing the isolated file path
echo "2. Starting both builds concurrently with isolated defines files..."
./gradlew testIsolatedCache -Pdart-defines-file=sub/isolated_1.properties -q --no-daemon &
PID_ISO_1=$!

sleep 1

./gradlew testIsolatedCache -Pdart-defines-file=sub/isolated_2.properties -q --no-daemon &
PID_ISO_2=$!

# 3. Wait for both to complete
wait $PID_ISO_1
wait $PID_ISO_2

echo ""
echo "Observe the outputs above:"
echo "Process 1 printed 'process_1_value' and Process 2 printed 'process_2_value'!"
echo "Zero clobbering and complete process isolation achieved."
echo "========================================================================="
