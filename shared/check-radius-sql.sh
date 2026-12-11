#!/bin/bash
set -euo pipefail
CONF=/shared/wpa_supplicant-wired.conf
USER_NAME=$(sed -n 's/^[[:space:]]*identity="\([^"]*\)".*/\1/p' "$CONF" | head -1)
USER_PASSWORD=$(sed -n 's/^[[:space:]]*password="\([^"]*\)".*/\1/p' "$CONF" | head -1)
test -n "$USER_NAME" && test -n "$USER_PASSWORD"
if radtest "$USER_NAME" "$USER_PASSWORD" 127.0.0.1 0 testing123 > /tmp/radius-sql-test.log 2>&1; then
    grep -q 'Access-Accept' /tmp/radius-sql-test.log
    echo 'SQL/PAP authentication: Access-Accept'
else
    if grep -q 'Access-Reject' /tmp/radius-sql-test.log; then
        echo 'SQL/PAP authentication: Access-Reject'
    else
        echo 'SQL/PAP authentication: no response'
    fi
    exit 1
fi
