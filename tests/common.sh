#!/usr/bin/env bash
set -u

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
MAGICK=${MAGICK:-"$ROOT/bin/bloodymagick"}
FIXTURES=${FIXTURES:-"$ROOT/spec/assets/fixtures"}

identify() {
  "$MAGICK" identify "$@"
}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

TAP_NUM=0
TAP_FAILED=0

tap_plan() {
  echo "1..$1"
}

tap_ok() {
  TAP_NUM=$((TAP_NUM + 1))
  echo "ok $TAP_NUM - $1"
}

tap_fail() {
  TAP_NUM=$((TAP_NUM + 1))
  TAP_FAILED=$((TAP_FAILED + 1))
  echo "not ok $TAP_NUM - $1"
  shift
  for line in "$@"; do echo "# $line"; done
}

tap_eq() {
  local label=$1
  local expected=$2
  local actual=$3
  if [ "X$actual" = "X$expected" ]; then
    tap_ok "$label"
  else
    tap_fail "$label" "expected: $expected" "actual: $actual"
  fi
}

tap_run() {
  local label=$1
  shift
  if "$@" >/dev/null 2>&1; then
    tap_ok "$label"
  else
    tap_fail "$label" "command failed: $*"
  fi
}

tap_finish() {
  if [ "$TAP_FAILED" -eq 0 ]; then
    exit 0
  fi
  echo "# $TAP_FAILED failed"
  exit 1
}
