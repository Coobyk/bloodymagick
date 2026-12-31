#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
export MAGICK=${MAGICK:-"$ROOT/bin/bloodymagick"}
export IDENTIFY=${IDENTIFY:-"$MAGICK identify"}
export FIXTURES=${FIXTURES:-"$ROOT/spec/assets/fixtures"}

if [ ! -x "$MAGICK" ]; then
  echo "run_upstream_tests: missing $MAGICK (run make build)" >&2
  exit 1
fi

failed=0
count=0
for test in "$ROOT"/tests/cli/*.tap "$ROOT"/tests/cli/coders/*.tap "$ROOT"/tests/cli/options/*.tap; do
  [ -f "$test" ] || continue
  count=$((count + 1))
  echo "# $test"
  if ! bash "$test"; then
    failed=1
  fi
done

if [ "$failed" -ne 0 ]; then
  echo "upstream test port: FAILED ($count files)" >&2
  exit 1
fi
echo "upstream test port: OK ($count files)"
