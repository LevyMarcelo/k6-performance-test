
#!/usr/bin/env bash

set -Eeuo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="$REPO_ROOT/scripts/run-k6.sh"
REPORTS_DIR="$REPO_ROOT/reports"
LOG_DIR="$REPORTS_DIR/log"

PROFILES=(
  smoke
  load
  stress
  spike
  soak
)

# Validate individual runner.
if [[ ! -f "$RUNNER" ]]; then
  echo "Error: run-k6.sh was not found." >&2
  exit 1
fi

# Create a unique execution identifier.
EXECUTION_ID="$(date '+%Y%m%d-%H%M%S')-$$"

SUITE_REPORT_DIR="$REPORTS_DIR/dashboard-suite/$EXECUTION_ID"
INDEX_FILE="$SUITE_REPORT_DIR/index.html"

mkdir -p "$LOG_DIR" "$SUITE_REPORT_DIR"

# Track the execution status of each profile.
STATUS=()

for PROFILE in "${PROFILES[@]}"; do
  STATUS+=("NOT RUN")
done

# Generate an index even if the suite fails or is interrupted.
generate_index() {
  {
    cat <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>k6 Test Suite - $EXECUTION_ID</title>
  <style>
    body {
      font-family: Arial, sans-serif;
      max-width: 900px;
      margin: 40px auto;
      padding: 0 20px;
      line-height: 1.5;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-top: 24px;
    }
    th, td {
      padding: 12px;
      border: 1px solid #ddd;
      text-align: left;
    }
    th {
      background: #f3f3f3;
    }
  </style>
</head>
<body>
  <h1>k6 Test Suite</h1>
  <p><strong>Execution ID:</strong> $EXECUTION_ID</p>
  <table>
    <thead>
      <tr>
        <th>Profile</th>
        <th>Status</th>
        <th>HTML Report</th>
      </tr>
    </thead>
    <tbody>
EOF

    for i in "${!PROFILES[@]}"; do
      PROFILE="${PROFILES[$i]}"
      PROFILE_STATUS="${STATUS[$i]}"
      REPORT_FILE="${PROFILE}.html"

      if [[ -f "$SUITE_REPORT_DIR/$REPORT_FILE" ]]; then
        REPORT_LINK="<a href=\"$REPORT_FILE\">Open report</a>"
      else
        REPORT_LINK="Not generated"
      fi

      printf '      <tr><td>%s</td><td>%s</td><td>%s</td></tr>\n' \
        "$PROFILE" "$PROFILE_STATUS" "$REPORT_LINK"
    done

    cat <<EOF
    </tbody>
  </table>
</body>
</html>
EOF
  } > "$INDEX_FILE"
}

trap generate_index EXIT

echo "Starting k6 test suite."
echo "Execution ID: $EXECUTION_ID"
echo "Profiles: ${PROFILES[*]}"
echo "HTML reports: $SUITE_REPORT_DIR"
echo "Logs: $LOG_DIR"
echo

# Execute profiles sequentially and stop on the first failure.
for i in "${!PROFILES[@]}"; do
  PROFILE="${PROFILES[$i]}"
  LOG_FILE="$LOG_DIR/${EXECUTION_ID}-${PROFILE}.log"
  REPORT_FILE="$SUITE_REPORT_DIR/${PROFILE}.html"

  STATUS[$i]="RUNNING"

  echo "========================================"
  echo "Starting profile: $PROFILE"
  echo "Log: $LOG_FILE"
  echo "HTML report: $REPORT_FILE"
  echo "========================================"

  if K6_WEB_DASHBOARD_PORT=-1 \
    K6_WEB_DASHBOARD_EXPORT="$REPORT_FILE" \
    "$RUNNER" "$PROFILE" --dashboard 2>&1 | tee "$LOG_FILE"; then

    STATUS[$i]="SUCCESS"
    echo
    echo "Profile '$PROFILE' completed successfully."
  else
    EXIT_CODE=$?
    STATUS[$i]="FAILED"

    echo >&2
    echo "Error: Profile '$PROFILE' failed." >&2
    echo "Exit code: $EXIT_CODE" >&2
    echo "Log preserved at: $LOG_FILE" >&2
    echo "Remaining profiles will not be executed." >&2

    exit "$EXIT_CODE"
  fi

  echo
done

echo "========================================"
echo "All k6 profiles completed successfully."
echo "Execution ID: $EXECUTION_ID"
echo "Index: $INDEX_FILE"
echo "========================================"
