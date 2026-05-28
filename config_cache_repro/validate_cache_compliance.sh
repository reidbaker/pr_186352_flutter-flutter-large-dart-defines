#!/bin/bash
set -euo pipefail

# SCRIPT_DIR of this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "========================================================================="
echo " Gradle Configuration Cache Compliance Validator"
echo "========================================================================="

# Helper to write sub/local.properties
mkdir -p sub
write_defines() {
  echo "flutter.dart-defines=$1" > sub/local.properties
}

# Ensure file exists
write_defines "initial_value"

echo ""
echo "Running Gradle configuration cache validation..."
echo ""
echo "Note on Gradle's Behavior:"
echo "Modern Gradle daemons use native agent interception to track standard Java I/O"
echo "calls at configuration time. However, this direct file access is considered"
echo "non-compliant and will fail under strict configuration sandboxing or in future"
echo "Gradle versions."
echo ""

# Run scenario A
echo "------------------------------------------------------------------------"
echo "Scenario A: Broken/Non-compliant (Direct Java File I/O)"
echo "------------------------------------------------------------------------"
write_defines "val_1"
./gradlew testBrokenCache --configuration-cache -q

# Run scenario B
echo "------------------------------------------------------------------------"
echo "Scenario B: Correct/Compliant (Gradle Providers API)"
echo "------------------------------------------------------------------------"
write_defines "val_1"
./gradlew testCorrectCache --configuration-cache -q

echo ""
echo "Compliance Check:"
echo "To ensure configuration cache compliance for future Gradle releases,"
echo "use Scenario B (Providers API)."
echo "========================================================================="
