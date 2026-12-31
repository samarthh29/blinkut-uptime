#!/usr/bin/env bash
# Opens the live site and fails if it is down. GitHub emails the owner when this fails.
set -u
SITE="${SITE:-https://blinkut-flash-sale-is9m.onrender.com}"
PAUSE="${PAUSE:-30}"

if [ "$(TZ=Asia/Kolkata date +%Y%m%d)" -gt 20270131 ]; then
  echo "The contest period is over, so nothing to check. This repo can be deleted."
  exit 0
fi

# The free server sleeps, and waking it can take about a minute, so wait long and try 3 times.
check() {
  local path="$1" want="$2" body
  for try in 1 2 3; do
    if body=$(curl -sS --fail --max-time 100 "$SITE$path") && [[ "$body" == *"$want"* ]]; then
      echo "OK   $path (try $try)"
      return 0
    fi
    echo "Try $try failed: $path"
    [ "$try" -lt 3 ] && sleep "$PAUSE"
  done
  echo "DOWN $path. Check the Render dashboard first, then the Neon compute limit."
  return 1
}

check /health '"status":"ok"' && check /dashboard '<html'
