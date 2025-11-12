#!/bin/bash
LOGFILE="demo/vpc_tests.log"

echo "🧪 Running all VPC tests — logs will be saved to $LOGFILE"
mkdir -p demo

# Use 'script' to capture all output
script -q -c "bash tests_sequence.sh" "$LOGFILE"

echo "✅ Test session completed! Check demo/vpc_tests.log"
