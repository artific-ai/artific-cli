#!/usr/bin/env bash
# Run one step of a bundle release with the `artific` install.sh put on the PATH. ARTIFIC_ARGS is
# split on whitespace and never globbed; an empty ARTIFIC_ENDPOINT or ARTIFIC_API_KEY is removed,
# because the command reads an empty variable as one that is set.
set -euo pipefail

[ -n "${ARTIFIC_COMMAND:-}" ] || {
  echo "artific: the command input is empty." >&2
  exit 1
}
[ -n "${ARTIFIC_ENDPOINT:-}" ] || unset ARTIFIC_ENDPOINT
[ -n "${ARTIFIC_API_KEY:-}" ] || unset ARTIFIC_API_KEY

read -r -a words <<< "${ARTIFIC_ARGS:-}"
exec artific "$ARTIFIC_COMMAND" ${words[@]+"${words[@]}"}
