#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$REPO_ROOT/.env"
REPORTS_DIR="$REPO_ROOT/reports"

PROFILE="smoke"
PROFILE_SELECTED=false
DASHBOARD_ENABLED=false

# Parse command-line arguments.
for arg in "$@"; do
  case "$arg" in
    smoke|load|stress|spike|soak)
      if [[ "$PROFILE_SELECTED" == true ]]; then
        echo "Error: Only one test profile can be selected." >&2
        echo "Usage: $0 [smoke|load|stress|spike|soak] [--dashboard]" >&2
        exit 1
      fi

      PROFILE="$arg"
      PROFILE_SELECTED=true
      ;;
    --dashboard)
      if [[ "$DASHBOARD_ENABLED" == true ]]; then
        echo "Error: --dashboard can only be specified once." >&2
        exit 1
      fi

      DASHBOARD_ENABLED=true
      ;;
    *)
      echo "Error: Unsupported option '$arg'." >&2
      echo "Usage: $0 [smoke|load|stress|spike|soak] [--dashboard]" >&2
      exit 1
      ;;
  esac
done

# Resolve selected test script.
case "$PROFILE" in
  smoke)
    TEST_SCRIPT="$REPO_ROOT/tests/quotes/smoke.js"
    ;;
  load)
    TEST_SCRIPT="$REPO_ROOT/tests/quotes/load.js"
    ;;
  stress)
    TEST_SCRIPT="$REPO_ROOT/tests/quotes/stress.js"
    ;;
  spike)
    TEST_SCRIPT="$REPO_ROOT/tests/quotes/spike.js"
    ;;
  soak)
    TEST_SCRIPT="$REPO_ROOT/tests/quotes/soak.js"
    ;;
esac

# Validate k6 installation.
if ! command -v k6 >/dev/null 2>&1; then
  echo "Error: k6 was not found in PATH." >&2
  exit 1
fi

# Validate selected test script.
if [[ ! -f "$TEST_SCRIPT" ]]; then
  echo "Error: Test script for profile '$PROFILE' was not found." >&2
  exit 1
fi

# Validate environment file.
if [[ ! -f "$ENV_FILE" ]]; then
  echo "Error: .env file was not found." >&2
  exit 1
fi

# Read BASE_URL from .env.
BASE_URL=""
BASE_URL_FOUND=false

while IFS= read -r line || [[ -n "$line" ]]; do
  line="${line%$'\r'}"

  [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue

  if [[ "$line" =~ ^[[:space:]]*BASE_URL=(.*)$ ]]; then
    if [[ "$BASE_URL_FOUND" == true ]]; then
      echo "Error: BASE_URL must be defined only once in .env." >&2
      exit 1
    fi

    BASE_URL="${BASH_REMATCH[1]}"
    BASE_URL_FOUND=true
  else
    echo "Error: Unsupported configuration in .env." >&2
    exit 1
  fi
done < "$ENV_FILE"

if [[ "$BASE_URL_FOUND" != true || -z "$BASE_URL" ]]; then
  echo "Error: BASE_URL must be configured in .env." >&2
  exit 1
fi

# Configure optional dashboard and HTML report export.
if [[ "$DASHBOARD_ENABLED" == true ]]; then
  RUN_ID="$(date '+%Y%m%d-%H%M%S')-$$"

  # Use an externally provided report path when running as part of a suite.
  if [[ -n "${K6_WEB_DASHBOARD_EXPORT:-}" ]]; then
    DASHBOARD_REPORT="$K6_WEB_DASHBOARD_EXPORT"
  else
    DASHBOARD_DIR="$REPORTS_DIR/dashboard-single"
    DASHBOARD_REPORT="$DASHBOARD_DIR/${RUN_ID}-${PROFILE}.html"
  fi

  mkdir -p "$(dirname "$DASHBOARD_REPORT")"

  export K6_WEB_DASHBOARD=true
  export K6_WEB_DASHBOARD_HOST=127.0.0.1
  export K6_WEB_DASHBOARD_PORT="${K6_WEB_DASHBOARD_PORT:-5665}"
  if [[ "$PROFILE" == "smoke" ]]; then
    export K6_WEB_DASHBOARD_PERIOD=250ms
  else
    export K6_WEB_DASHBOARD_PERIOD=1s
  fi
  export K6_WEB_DASHBOARD_OPEN=false
  export K6_WEB_DASHBOARD_EXPORT="$DASHBOARD_REPORT"
fi

# Execute selected profile from repository root.
cd "$REPO_ROOT"

echo "Executing k6 profile: $PROFILE"

if [[ "$DASHBOARD_ENABLED" == true ]]; then
  echo "Web dashboard: http://localhost:5665"
  echo "HTML report: $DASHBOARD_REPORT"
fi

k6 run -e "BASE_URL=$BASE_URL" "$TEST_SCRIPT"
