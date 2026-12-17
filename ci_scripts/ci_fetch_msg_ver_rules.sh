#!/bin/bash

# Message version rules download script
# Downloads the latest rules file from the server
#
# Usage: ./ci_fetch_msg_ver_rules.sh --app=<app>
#
# Arguments:
#   --app   App identifier (required), used to build the server API path
#           Example: --app=mosavi
#
# Environment variables:
#   MSG_VER_RULES_BASE_URL  Base URL of the rules API, e.g. https://rules.example.com
#   MSG_VER_RULES_TOKEN     X-Token for the rules API
#   If either is unset, the download is skipped and the app uses the default rules

# Constants
BASE_URL="${MSG_VER_RULES_BASE_URL:-}"
X_TOKEN="${MSG_VER_RULES_TOKEN:-}"

# Parse command-line arguments
APP=""
for arg in "$@"; do
    case $arg in
        --app=*)
            APP="${arg#*=}"
            ;;
    esac
done

# app identifies which application the server-side rules belong to; without it the request path cannot be built.
if [ -z "$APP" ]; then
    echo "error: Missing required app parameter (expected: --app=<app>)"
    exit 1
fi

# Only the production rules are used by the app.
BUILD_TYPE="prod"
RULES_DIR="MOSS/Resource/RemoteFiles"
OUTPUT_PATH_TARGET="${RULES_DIR}/message_version_rules_prod.txt"
TMP_OUTPUT_PATH="${RULES_DIR}/message_version_rules.tmp"

# External developers have no rules API configured, so skip the download; keep an empty file so Copy Bundle Resources still succeeds.
if [ -z "$BASE_URL" ] || [ -z "$X_TOKEN" ]; then
    mkdir -p "$RULES_DIR"
    [ -e "$OUTPUT_PATH_TARGET" ] || touch "$OUTPUT_PATH_TARGET"
    echo "warning: MSG_VER_RULES_BASE_URL or MSG_VER_RULES_TOKEN is not set, skipping message version rules download"
    exit 0
fi

handle_failure() {
    local reason="$1"

    # Debug builds may reuse local rules so local debugging is not blocked when the server is unavailable; other builds must still download successfully.
    if [ "${CONFIGURATION:-}" = "Debug" ] && [ -s "$OUTPUT_PATH_TARGET" ]; then
        echo "warning: ${reason}"
        if [ -s "$TMP_OUTPUT_PATH" ]; then
            echo "warning: Response (truncated to 2KB): $(head -c 2048 "$TMP_OUTPUT_PATH")"
        fi
        rm -f "$TMP_OUTPUT_PATH"
        echo "warning: buildType=${BUILD_TYPE} download failed, using local ${BUILD_TYPE} rules: $OUTPUT_PATH_TARGET"
        return 0
    fi

    echo "error: ${reason}"
    if [ -s "$TMP_OUTPUT_PATH" ]; then
        echo "error: Response (truncated to 2KB): $(head -c 2048 "$TMP_OUTPUT_PATH")"
    fi
    rm -f "$TMP_OUTPUT_PATH"

    return 1
}

echo ">>> Fetching message version rules (app: $APP, buildType: $BUILD_TYPE)..."

# CI uses a clean checkout and the RemoteFiles directory may not exist; create it first so curl -o does not fail.
mkdir -p "$RULES_DIR"

# Download the file
HTTP_CODE=$(curl -sSL -w "%{http_code}" \
    -H "X-Token: ${X_TOKEN}" \
    "${BASE_URL}/${APP}/event-rule?buildType=${BUILD_TYPE}" \
    -o "$TMP_OUTPUT_PATH")
CURL_EXIT_CODE=$?

if [ "$CURL_EXIT_CODE" -eq 0 ] && [ "$HTTP_CODE" -eq 200 ] && [ -s "$TMP_OUTPUT_PATH" ]; then
    # Extract the data.rule field
    RULE=$(python3 -c "import json,sys; d=json.load(sys.stdin); print(d['data']['rule'])" < "$TMP_OUTPUT_PATH" 2>/dev/null)
    if [ -n "$RULE" ]; then
        mkdir -p "$RULES_DIR"
        echo "$RULE" > "$OUTPUT_PATH_TARGET"
        rm -f "$TMP_OUTPUT_PATH"
        echo ">>> Successfully downloaded to $OUTPUT_PATH_TARGET"
    else
        handle_failure "Failed to parse response" || exit 1
    fi
else
    handle_failure "Failed to download message_version_rules (curlExit=$CURL_EXIT_CODE, HTTP $HTTP_CODE)" || exit 1
fi
