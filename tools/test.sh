#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
app_dir="${APP_DIR:-$root/app}"
[ -f "$app_dir/pubspec.yaml" ] || app_dir="$root"
entry="test/main_test.dart"
max_shards=4
shards=""

while [ $# -gt 0 ]; do
  case "$1" in
    --shards) shards="${2:-}"; shift 2 ;;
    --shards=*) shards="${1#*=}"; shift ;;
    *) echo "usage: tools/test.sh [--shards N]" >&2; exit 2 ;;
  esac
done

if [ ! -f "$app_dir/$entry" ]; then
  echo "missing $entry: run scaffold_area.py --sync to generate the test aggregators" >&2
  exit 1
fi

unreachable="$(
  cd "$app_dir"
  comm -23 \
    <(find test \( -name '*_test.dart' ! -path test/main_test.dart \) -o -name main_tests.dart | sort) \
    <(find test \( -name main_tests.dart -o -path test/main_test.dart \) -exec awk -F"'" \
      '/^import / && $2 !~ /^package:/ { dir = FILENAME; sub(/\/[^\/]*$/, "", dir); print dir "/" $2 }' {} + | sort)
)"
if [ -n "$unreachable" ]; then
  printf 'not reachable from %s, run scaffold_area.py --sync:\n%s\n' "$entry" "$unreachable" >&2
  exit 1
fi

if [ -z "$shards" ]; then
  cores="$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 2)"
  shards=$((cores / 2))
  [ "$shards" -gt "$max_shards" ] && shards=$max_shards
  [ "$shards" -lt 1 ] && shards=1
fi
case "$shards" in
  '' | *[!0-9]* | 0) echo "--shards must be a positive integer" >&2; exit 2 ;;
esac

if [ "$shards" -eq 1 ]; then
  (cd "$app_dir" && flutter test "$entry")
  exit
fi

config="$app_dir/.dart_tool/package_config.json"
if [ ! -f "$config" ] || [ "$app_dir/pubspec.yaml" -nt "$config" ] || [ "$app_dir/pubspec.lock" -nt "$config" ]; then
  (cd "$app_dir" && flutter pub get >/dev/null)
fi

logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT
pids=()
started=$SECONDS
for ((index = 0; index < shards; index++)); do
  (cd "$app_dir" && flutter test --no-pub --total-shards "$shards" --shard-index "$index" "$entry") \
    >"$logs/$index.log" 2>&1 &
  pids+=("$!")
  while kill -0 "${pids[$index]}" 2>/dev/null && ! grep -aqE '[0-9]+:[0-9]+ \+[0-9]+' "$logs/$index.log"; do
    sleep 0.2
  done
done

failed=()
for ((index = 0; index < shards; index++)); do
  status="passed"
  if ! wait "${pids[$index]}"; then
    if grep -q "native_assets" "$logs/$index.log" &&
      (cd "$app_dir" && flutter test --no-pub --total-shards "$shards" --shard-index "$index" "$entry") \
        >"$logs/$index.log" 2>&1; then
      status="passed after a build-folder race"
    else
      status="FAILED"
      failed+=("$index")
    fi
  fi
  summary="$(grep -aoE '[0-9]+:[0-9]+ \+[0-9]+.*' "$logs/$index.log" | tail -n 1 || true)"
  printf 'shard %d/%d %s: %s\n' "$((index + 1))" "$shards" "$status" "$summary"
done

for index in "${failed[@]+"${failed[@]}"}"; do
  printf '\n== shard %d/%d output\n' "$((index + 1))" "$shards"
  cat "$logs/$index.log"
done
printf 'tests %s in %ss across %d shards\n' "$([ ${#failed[@]} -eq 0 ] && echo passed || echo failed)" "$((SECONDS - started))" "$shards"
[ ${#failed[@]} -eq 0 ]
