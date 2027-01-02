#!/usr/bin/env bash
# Fails when a version this project runs on stops getting security fixes soon, or already has.
# The dates come from https://endoflife.date. Run by .github/workflows/end-of-support.yml, or by hand.
# Usage: scripts/check-end-of-support.sh [days of notice, 60 by default]
set -euo pipefail

NOTICE_DAYS="${1:-60}"
cd "$(dirname "$0")/.."

image_version() { # the version in the first "FROM <image>:<version>" of the Dockerfile
  sed -nE "s#^FROM $1([0-9]+(\.[0-9]+)?).*#\1#p" docker/Dockerfile | head -n 1
}

failed=0
check() {
  local product="$1" version="$2" end days
  if [[ -z "$version" ]]; then
    echo "::error::$product: its version was not found, correct scripts/check-end-of-support.sh"
    failed=1
    return
  fi
  if ! end=$(curl -fsS --retry 3 --max-time 20 "https://endoflife.date/api/v1/products/$product/releases/$version/" \
    | jq -er '.result.eolFrom'); then
    echo "::error::$product $version: no end date found on endoflife.date"
    failed=1
    return
  fi
  days=$(( ($(date -u -d "$end" +%s) - $(date -u +%s)) / 86400 ))
  if (( days < NOTICE_DAYS )); then
    echo "::error::$product $version: support ends on $end ($days days), plan the upgrade"
    failed=1
  else
    echo "$product $version: supported until $end ($days days)"
  fi
}

check symfony "$(jq -r '.extra.symfony.require // empty' api/composer.json | grep -oE '^[0-9]+\.[0-9]+' || true)"
check php "$(image_version 'dunglas/frankenphp:[0-9.]+-php')"
check nodejs "$(image_version 'node:')"
check debian "$(image_version 'debian:')"

exit "$failed"
