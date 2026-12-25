#!/usr/bin/env bash
set -euo pipefail

# docker-compose-all.sh
# Usage: ./docker-compose-all.sh <command> [args...]
# Scans the current directory for docker-compose.*.yml and docker-compose.yml files
# and runs `docker compose -f <file> -f <file> ... <command> [args...]`.

if [ $# -lt 1 ]; then
  echo "Usage: $0 <command> [args...]"
  exit 2
fi

cmd="$1"
shift || true

run_in_dir() {
  local dir="$1"
  shift
  local pat f
  local patterns=(docker-compose.*.yml docker-compose.yml)
  local compose_args=()

  cd "$dir" || return 1
  echo "Running in: $(pwd)"

  for pat in "${patterns[@]}"; do
    # If a glob has no matches, it stays literal and is ignored by the file check.
    for f in $pat; do
      if [ -f "$f" ]; then
        compose_args+=( -f "$f" )
      fi
    done
  done

  if [ ${#compose_args[@]} -eq 0 ]; then
    echo "No docker-compose files found in $(pwd). Looking for patterns: ${patterns[*]}" >&2
    return 1
  fi

  docker compose "${compose_args[@]}" "$cmd" "$@"
}

DIRS=("/home/jeremy/docker" "/projects/Savor-My-Flavor")
for dir in "${DIRS[@]}"; do
  run_in_dir "$dir" "$@"
done
