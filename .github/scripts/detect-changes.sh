#!/usr/bin/env bash
set -euo pipefail

EVENT_NAME="${EVENT_NAME:-}"
BASE_SHA="${BASE_SHA:-}"
BEFORE_SHA="${BEFORE_SHA:-}"
HEAD_SHA="${HEAD_SHA:-}"

mapfile -t all_features < <(
  for f in src/*/devcontainer-feature.json; do
    [ -f "$f" ] || continue
    basename "$(dirname "$f")"
  done | LC_ALL=C sort
)

run_all=false
run_global=false
changed_files=""

if [ "$EVENT_NAME" = "workflow_dispatch" ] || [ "$EVENT_NAME" = "schedule" ]; then
  run_all=true
  run_global=true
elif [ "$EVENT_NAME" = "pull_request" ]; then
  if [ -n "$BASE_SHA" ] && git cat-file -e "${BASE_SHA}^{commit}" 2>/dev/null; then
    changed_files="$(git diff --name-only "${BASE_SHA}...HEAD")"
  else
    run_all=true
    run_global=true
  fi
elif [ "$EVENT_NAME" = "push" ]; then
  if [ -n "$BEFORE_SHA" ] && \
     [ "$BEFORE_SHA" != "0000000000000000000000000000000000000000" ] && \
     git cat-file -e "${BEFORE_SHA}^{commit}" 2>/dev/null; then
    changed_files="$(git diff --name-only "${BEFORE_SHA}" "${HEAD_SHA}")"
  else
    run_all=true
    run_global=true
  fi
else
  run_all=true
  run_global=true
fi

declare -a changed_features=()
if [ "$run_all" = "false" ]; then
  while IFS= read -r path; do
    [ -n "$path" ] || continue
    case "$path" in
      .github/workflows/ci.yaml|.github/scripts/detect-changes.sh)
        run_all=true
        run_global=true
        ;;
      test/_global/*)
        run_global=true
        ;;
      src/*/README.md|src/*/NOTES.md)
        ;;
      src/*/*|test/*/*)
        feature="${path#*/}"
        feature="${feature%%/*}"
        if [ -f "src/${feature}/devcontainer-feature.json" ]; then
          changed_features+=("$feature")
          run_global=true
        fi
        ;;
    esac
  done <<< "$changed_files"
fi

declare -a selected=()
if [ "$run_all" = "true" ]; then
  selected=("${all_features[@]}")
  run_global=true
elif [ "${#changed_features[@]}" -gt 0 ]; then
  mapfile -t selected < <(printf '%s\n' "${changed_features[@]}" | LC_ALL=C sort -u)
fi

if [ "${#selected[@]}" -gt 0 ]; then
  features_json="$(jq -cn '$ARGS.positional' --args "${selected[@]}")"
  has_features=true
else
  features_json="[]"
  has_features=false
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  {
    echo "features=${features_json}"
    echo "has_features=${has_features}"
    echo "run_global=${run_global}"
  } >> "$GITHUB_OUTPUT"
fi

echo "Resolved CI targets: features=${features_json} has_features=${has_features} run_global=${run_global}"
