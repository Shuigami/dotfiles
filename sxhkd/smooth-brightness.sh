#!/usr/bin/env bash
# smooth-brightness.sh
# Smoothly transitions screen brightness using the `light` command.
# Usage:
#   ./smooth-brightness.sh 50    → set brightness to 50%
#   ./smooth-brightness.sh +10   → increase brightness by 10%
#   ./smooth-brightness.sh -10   → decrease brightness by 10%

# Exit if light is not found
command -v light >/dev/null 2>&1 || { echo "Error: 'light' is not installed."; exit 1; }

# Prevent multiple instances - skip if another is running
LOCKFILE="/tmp/smooth-brightness.lock"
if [[ -f "$LOCKFILE" ]]; then
  exit 0
fi
touch "$LOCKFILE"
trap "rm -f $LOCKFILE" EXIT

# Get current brightness as a float
current=$(light -G)
target_arg=$1

if [[ -z "$target_arg" ]]; then
  echo "Usage: $0 <target percentage or +N/-N>"
  exit 1
fi

# Determine target brightness (snap to nearest multiple of step size)
if [[ $target_arg == +* || $target_arg == -* ]]; then
  step_size=${target_arg#[+-]}  # Remove the +/- prefix to get the step size
  if [[ $target_arg == +* ]]; then
    # Round up to next multiple of step_size
    target=$(awk "BEGIN {print int(($current + $step_size) / $step_size) * $step_size}")
  else
    # Round down to previous multiple of step_size
    target=$(awk "BEGIN {t = int(($current - 0.001) / $step_size) * $step_size; print (t < $step_size) ? 1 : t}")
  fi
else
  target=$target_arg
fi

# Clamp values between 1 and 100
if (( $(awk "BEGIN {print ($target < 1)}") )); then target=1; fi
if (( $(awk "BEGIN {print ($target > 100)}") )); then target=100; fi

# Determine step direction and size
steps=10
diff=$(awk "BEGIN {print $target - $current}")
step=$(awk "BEGIN {print $diff / $steps}")

for ((i=0; i<$steps; i++)); do
  current=$(awk "BEGIN {print $current + $step}")
  light -S "$current" >/dev/null 2>&1
  sleep 0.0001
done

# Ensure final value is exactly the target
light -S "$target" >/dev/null 2>&1

